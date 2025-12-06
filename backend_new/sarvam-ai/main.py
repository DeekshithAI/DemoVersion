from fastapi import FastAPI, Form
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from dotenv import load_dotenv
from openai import OpenAI
import os
import time
import logging

# Optional transliteration setup
try:
    import importlib
    _sanscript_mod = importlib.import_module('indic_transliteration.sanscript')
    sanscript = _sanscript_mod.sanscript
    transliterate = _sanscript_mod.transliterate
except Exception:
    class sanscript:
        ITRANS = 'itrans'
        KANNADA = 'kannada'

    def transliterate(text, _from, _to):
        return text

# Initialize FastAPI
app = FastAPI(title="Sarvam AI Assistant", version="1.0")

# Setup basic logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("sarvam-ai")

# Enable CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all for dev
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Load environment variables and sanitize key
load_dotenv()
raw_key = os.getenv("SARVAM_API_KEY")
if raw_key:
    # Remove accidental surrounding quotes
    SARVAM_API_KEY = raw_key.strip().strip('"').strip("'")
    logger.info("SARVAM_API_KEY found in environment")
else:
    SARVAM_API_KEY = None
    logger.warning("SARVAM_API_KEY not set in environment. Requests to Sarvam API will fail.")

# Initialize Sarvam/OpenAI client safely
try:
    client = OpenAI(api_key=SARVAM_API_KEY, base_url="https://api.sarvam.ai/v1")
    logger.info("Initialized Sarvam/OpenAI client")
except Exception as e:
    logger.exception("Failed to initialize Sarvam/OpenAI client: %s", e)
    client = None


@app.get('/health')
async def health_check():
    """Simple health endpoint for the sarvam service.

    - reports whether the API key is present
    - returns 200 even if key missing (so process health is visible)
    """
    return JSONResponse(
        content={
            "status": "ok",
            "sarvam_api_key_present": bool(SARVAM_API_KEY)
        }
    )


@app.get('/check_sarvam')
async def check_sarvam():
    """Attempt a lightweight request to Sarvam API to validate credentials and connectivity.

    Returns a JSON with `ok: true` when a response is received; otherwise returns the error.
    """
    if client is None:
        return JSONResponse(status_code=500, content={"ok": False, "error": "Client not initialized"})

    try:
        response = client.chat.completions.create(
            model="sarvam-m",
            messages=[{"role": "user", "content": "Health check: say hello"}],
        )
        return JSONResponse(content={"ok": True, "message": str(response.choices[0].message.content)})
    except Exception as e:
        logger.exception("Sarvam health call failed: %s", e)
        return JSONResponse(status_code=500, content={"ok": False, "error": str(e)})

# System prompt definitions
SYSTEM_PROMPTS = {
    "en": """You are an agricultural assistant. 
    Answer farmers' questions about crops, soil, and weather in clear, concise English. 
    Provide practical and easy-to-follow guidance.""",

    "kn": """ನೀವು ಕೃಷಿ ಸಹಾಯಕರು. ಬೆಳೆಗಳು, ಮಣ್ಣು ಮತ್ತು ಹವಾಮಾನ ಕುರಿತ ಪ್ರಶ್ನೆಗಳಿಗೆ 
    ಸರಳ, ಸ್ಪಷ್ಟ ಮತ್ತು ಸಹಾಯಕ ಉತ್ತರಗಳನ್ನು ಕನ್ನಡದಲ್ಲಿ ನೀಡಿ."""
}


@app.post("/llm")
async def generate_response(prompt: str = Form(...), lang: str = Form("en")):
    """
    Handles AI chat response via Sarvam API
    """
    try:
        system_prompt = SYSTEM_PROMPTS.get(lang.lower(), SYSTEM_PROMPTS["en"])

        if client is None:
            raise RuntimeError("Sarvam/OpenAI client not initialized")

        retries = 2
        for attempt in range(retries):
            try:
                response = client.chat.completions.create(
                    model="sarvam-m",
                    messages=[
                        {"role": "system", "content": system_prompt},
                        {"role": "user", "content": prompt}
                    ]
                )
                ai_response = response.choices[0].message.content
                return JSONResponse(content={"response": ai_response})
            except Exception as inner_e:
                logger.exception("Error calling Sarvam API (attempt %d): %s", attempt + 1, inner_e)
                if attempt < retries - 1:
                    time.sleep(1)
                    continue
                raise inner_e

    except Exception as e:
        logger.exception("Sarvam Error: %s", e)
        return JSONResponse(
            status_code=500,
            content={"error": f"Sarvam API error: {str(e)}"}
        )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001)

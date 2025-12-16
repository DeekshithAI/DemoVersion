# ML Analysis Feature

## Overview

Machine Learning-based crop disease detection and tree counting features for coconut farms.

## Architecture

### Screens

#### Sideview Analysis (Disease Detection)

- **sideview_image_capture_screen.dart**: Single image analysis for quick disease check
  - Use: Analyze Crop feature
  - Flow: Camera/Gallery → Image → Analysis → Result
  - API: POST /sideview/analyze
- **sideview_video_capture_screen.dart**: Video analysis for comprehensive survey
  - Use: Drone Survey workflow
  - Flow: Record/Gallery → Video → Survey ID → Analysis → Result
  - API: POST /api/drone/sideview
  - Requirements: farmer_id, survey_id
- **sideview_result_screen.dart**: Display disease analysis results
  - Shows: Tree health, part-wise status (stem, bud, leaves), confidence scores
  - Navigation: Receives data from capture screens

#### Topview Analysis (Tree Detection)

- **topview_capture_screen.dart**: Capture aerial/overhead photos
  - Use: Count trees in farm area
  - Flow: Camera/Gallery → Image → Detection → Result
  - API: POST /api/drone/topview
- **topview_result_screen.dart**: Display detected trees
  - Shows: Tree count, locations, bounding boxes
  - Visualization: Annotated image with detected trees

### Services

#### sideview_api_service.dart

Handles all sideview disease detection API calls.

**Methods:**

- `analyzeVideo(videoFile, farmerId, surveyId)`: Analyze video for disease
- `analyzeImage(imageFile)`: Analyze single image

**Endpoints:**

- POST /api/drone/sideview - Video analysis (requires auth)
- POST /sideview/analyze - Single image analysis

### Data Flow

#### Sideview Video Analysis

```
User → Record/Select Video → Get farmer_id from FarmerService
  → Prompt for survey_id → Upload to API
  → Backend processes frames → Returns aggregated results
  → Display in SideviewResultScreen
```

#### Sideview Image Analysis

```
User → Capture/Select Image → Upload to API
  → Backend analyzes single image → Returns disease prediction
  → Display in MlResultScreen
```

#### Topview Detection

```
User → Capture/Select Photo → Upload to API
  → Backend runs YOLOv8 detection → Returns tree count + boxes
  → Display in TopviewResultScreen
```

## Routes

| Route                     | Screen                     | Purpose                        |
| ------------------------- | -------------------------- | ------------------------------ |
| `/ml-capture`             | SideviewImageCaptureScreen | Quick single image analysis    |
| `/sideview-video-capture` | SideviewVideoCaptureScreen | Comprehensive video analysis   |
| `/sideview-result`        | SideviewResultScreen       | Show disease detection results |
| `/topview-capture`        | TopviewCaptureScreen       | Tree counting from aerial view |
| `/topview-result`         | TopviewResultScreen        | Show detected trees            |

## Dependencies

- **image_picker**: Camera and gallery access
- **dio**: HTTP client for API calls
- **FarmerService**: User authentication (farmer_id)

## API Response Formats

### Sideview Video Analysis Response

```json
{
  "total_trees": 5,
  "survey_id": 123,
  "farmer_id": 456,
  "trees": [
    {
      "tree_id": 1,
      "parts": [
        {
          "part_type": "stem",
          "health_status": "healthy",
          "confidence": 0.95
        },
        {
          "part_type": "bud",
          "health_status": "diseased",
          "confidence": 0.87
        }
      ]
    }
  ]
}
```

### Topview Detection Response

```json
{
  "tree_count": 88,
  "detections": [
    {
      "x": 123,
      "y": 456,
      "width": 50,
      "height": 50,
      "confidence": 0.92
    }
  ]
}
```

## Backend Configuration

**Base URL**: http://192.168.1.100:8000

- Update in `sideview_api_service.dart` if backend IP changes

**Models:**

- Topview: YOLOv8 (final_best.pt) - Detection threshold: 0.15, min size: 50x50px
- Sideview: TensorFlow H5 (phase2_best.h5) - Disease classification

## Debugging Tips

1. **No farmer_id error**: User must set Farmer ID in Settings screen first
2. **Video upload fails**: Check file size (<100MB), format (mp4/mov)
3. **Detection returns 0 trees**: Check lighting, image quality, model thresholds
4. **API connection error**: Verify backend is running and IP is correct

## Future Enhancements

- [ ] Offline disease detection (TFLite model)
- [ ] Real-time video analysis preview
- [ ] Historical analysis comparison
- [ ] Export reports as PDF
- [ ] Multi-crop support (beyond coconut)

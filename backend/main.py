from fastapi import FastAPI, File, UploadFile
from fastapi.staticfiles import StaticFiles
import cv2, os
from ultralytics import YOLO
from urllib.parse import quote

app = FastAPI()

# Use your crack detection model
model = YOLO("models/best.pt")  # Path to your best.pt crack detection model

# Ensure upload and processed folders exist
os.makedirs("uploads", exist_ok=True)
os.makedirs("processed", exist_ok=True)

# ... your existing imports and setup ...

@app.post("/upload")
async def upload_video(video: UploadFile = File(...)):
    input_path = f"uploads/{video.filename}"
    output_path = f"processed/{video.filename}"

    # Save uploaded video
    with open(input_path, "wb") as f:
        f.write(await video.read())

    cap = cv2.VideoCapture(input_path)
    width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
    fps = cap.get(cv2.CAP_PROP_FPS) or 30.0

    fourcc = cv2.VideoWriter_fourcc(*'mp4v')
    out = cv2.VideoWriter(output_path, fourcc, fps, (width, height))

    # ----------------------------
    # Stats variables - ADD CRACK DENSITY PER FRAME
    # ----------------------------
    total_crack_area = 0.0
    total_frame_area = width * height
    total_crack_count = 0
    num_frames = 0
    crack_density_per_frame = []  # NEW: Track crack density for each frame
    # ----------------------------

    while cap.isOpened():
        ret, frame = cap.read()
        if not ret:
            break

        num_frames += 1

        # Downscale frame for faster inference
        small_frame = cv2.resize(frame, (640, 360))
        results = model(small_frame)

        # Scale boxes back to original resolution for stats
        scale_x = width / 640
        scale_y = height / 360

        frame_crack_area = 0.0
        crack_count = len(results[0].boxes) if results[0].boxes is not None else 0

        if results[0].boxes is not None:
            for box in results[0].boxes.xyxy:
                x1, y1, x2, y2 = box
                w = max((x2 - x1) * scale_x, 0)
                h = max((y2 - y1) * scale_y, 0)
                frame_crack_area += w * h

        total_crack_area += frame_crack_area
        total_crack_count += crack_count
        
        # NEW: Calculate and store crack density for this frame
        frame_crack_density = (frame_crack_area / total_frame_area) * 100 if total_frame_area > 0 else 0
        crack_density_per_frame.append(float(frame_crack_density))

        # Annotate every frame for full preview
        annotated = results[0].plot()
        annotated_full = cv2.resize(annotated, (width, height))
        out.write(annotated_full)

    cap.release()
    out.release()

    # ----------------------------
    # Final Stats
    # ----------------------------
    avg_crack_density = total_crack_count / num_frames if num_frames > 0 else 0
    
    if num_frames > 0 and total_frame_area > 0:
        crack_coverage = total_crack_area / (total_frame_area * num_frames)
    else:
        crack_coverage = 0.0
    
    coverage_percentage = float(crack_coverage * 100)

    processed_url = f"http://change-this-to-your-ip:8000/video/{quote(video.filename)}"

    return {
        "processed_url": processed_url,
        "stats": {
            "coverage_percentage": coverage_percentage,
            "avg_cracks_per_frame": avg_crack_density,
            "crack_density_per_frame": crack_density_per_frame  # NEW: Return per-frame data
        }
    }

# Serve processed videos
app.mount("/video", StaticFiles(directory="processed"), name="video")

# How to run Surview

## Overview

Sequetrics SurView is a dashboard app that analyzes runway videos for cracks. Upload a video, and it'll show you where the cracks are and give you stats on crack coverage. It's currently in testing and only works on Xcode iOS simulator on a Mac.

<img src="frontend/assets/images/screenshot.jpg" alt="alt text" width="808"/>

## How to set up

To simulate SurView on Mac, you must first have some prerequisites ready.

### Prerequisites

- Have **Python 3.13+** installed
- It is recommended that you use a Python virtual environment (how-to in tutorial below)
- Flutter SDK 3.0+ (for runnning flutter apps)
- Xcode (contains the iPad simulator and allows us to run iOS apps)
- pip (python package manager)

### Set Up Backend & Frontend

#### In terminal

**Backend setup:**

- Make sure you're in the backend directory (you can do _cd /path/to/backend_)
- Paste _python3 -m venv venv_ to create a virtual environment (venv)
- Paste _source venv/bin/activate_ to start venv
- Paste _pip install fastapi uvicorn opencv-python ultralytics numpy_ to install required backend packages
- Paste _pip install python-multipart_

**Frontend setup:**

- Make sure you're in the frontend directory (you can do _cd /path/to/frontend_)
- Install flutter dependencies via _flutter pub get_

#### In mainy.py file (backend/main.py)

- Update the address in the processed_url (line 101) to match your local network IP
- You can see your mac's IP by pasting _ifconfig -l | xargs -n1 ipconfig getifaddr_ in terminal

#### In video_preview_card.dart file (frontend/lib/pages/home/widgets/video_preview_card.dart)

- Update the address in the url (line 43) to match your local network IP

## How to run

#### 1. Navigate to backend folder in terminal

_cd path/to/backend_

##### 2. Start the server

Activate venv via 

_source venv/bin/activate_

and run 

_uvicorn main:app --host 0.0.0.0 --port 8000 --reload_

##### 3. Launch the iPad simulator

In another terminal:

_open -a Simulator_

In the simulator app, choose your desired iPad, running iOS 26

##### 4. Get your simulator's device ID

_xcrun simctl list | grep "iPad"_

Look for a string like: 2B87AABC-BB4D-43D7-A6A5-4CC6AB50FBBE and copy it

The iPad you have open should have "Booted" shown

##### 5. Run the flutter app on that device

_flutter run -d your_device_id_

## How to use

1. Tap the orange "Upload Video" button

2. In the simulator, you can use any MP4 video file you have

3. The app will send it to the backend for processing

4. Wait a while (progress indicator should show & backend terminal should be processing each frame)

5. Results should be shown after backend has finished work
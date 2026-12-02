import os
import math
import subprocess
import time
from PIL import Image, ImageDraw, ImageFont

WIDTH = 1920
HEIGHT = 1080
FPS = 30
DURATION = 35.0
TOTAL_FRAMES = int(DURATION * FPS)

FFMPEG_PATH = r"C:\Users\Ohi\AppData\Local\Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-9.1-full_build\bin\ffmpeg.exe"
AUDIO_PATH = r"E:\BAUST\ZH Projects\Agrismart\final_soundtrack_35s.aac"
OUTPUT_VIDEO = r"E:\BAUST\ZH Projects\Agrismart\AgriSmart_BD_35s_Showcase.mp4"

# Scenes configuration
SCENES = [
    {
        "start": 0.0,
        "end": 7.0,
        "tag": "AI-POWERED PRECISION FARMING",
        "title": "AgriSmart-BD Platform",
        "sub": "Smart Agriculture & Digital Farmer Ecosystem for Bangladesh",
        "bullets": [
            "AI Computer Vision, IoT Sensors & Real-Time Analytics",
            "Bilingual Accessibility in Bangla & English",
            "Field-Tested Ergonomics Aligned with National DAE Standards"
        ],
        "img": "video_assets/scene1_dashboard.png"
    },
    {
        "start": 7.0,
        "end": 14.0,
        "tag": "COMPUTER VISION DIAGNOSTICS",
        "title": "AI Crop Disease Doctor",
        "sub": "Instant Smartphone Diagnosis for Field Crop Pathogens",
        "bullets": [
            "96.4% Accuracy on Rice Blast, Potato Late Blight & BLB",
            "Deep Symptoms Breakdown & Observable Pathology",
            "Targeted Chemical Dosages & Organic IPM Solutions"
        ],
        "img": "video_assets/scene2_disease.png"
    },
    {
        "start": 14.0,
        "end": 21.0,
        "tag": "REAL-TIME IOT TELEMETRY",
        "title": "Smart Farm & Irrigation",
        "sub": "Precision Water Management & Soil Health Telemetry",
        "bullets": [
            "Live Soil Moisture, Soil pH & N-P-K Nutrient Profiling",
            "Automated LoRa / ESP32 Solar Tube-Well Pump Triggers",
            "34% Water Conservation (42,500 Liters Saved This Season)"
        ],
        "img": "video_assets/scene3_iot.png"
    },
    {
        "start": 21.0,
        "end": 28.0,
        "tag": "CLIMATE RESILIENCE & COMMERCE",
        "title": "Agro-Weather & Krishi Market",
        "sub": "DAE Advisory Bulletins & Fair Wholesale Trade",
        "bullets": [
            "7-Day Hyperlocal Forecast & Kalbaishakhi Storm Warnings",
            "Live DAM (Dept. of Agricultural Marketing) Price Ticker",
            "Direct Farmer-to-Buyer Marketplace & Seed Procurement"
        ],
        "img": "video_assets/scene4_market.png"
    },
    {
        "start": 28.0,
        "end": 35.0,
        "tag": "DIGITAL EMPOWERMENT",
        "title": "24/7 Krishi AI Assistant",
        "sub": "Empowering Bangladesh Farmers Through Smart Technology",
        "bullets": [
            "Bilingual Voice & Text Conversational Agronomic Advisory",
            "1-Tap Direct Call to National Krishi Hotline (16123)",
            "Sustainable, Scalable & High-Yield Precision Farming"
        ],
        "img": "video_assets/scene5_chat.png"
    }
]

# Preload fonts
font_title = ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf", 52)
font_sub = ImageFont.truetype(r"C:\Windows\Fonts\segoeui.ttf", 22)
font_tag = ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf", 14)
font_brand_title = ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf", 26)
font_brand_sub = ImageFont.truetype(r"C:\Windows\Fonts\segoeui.ttf", 20)
font_bullet = ImageFont.truetype(r"C:\Windows\Fonts\segoeui.ttf", 22)
font_timeline = ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf", 13)

# Preload and resize phone images
PHONE_W, PHONE_H = 416, 834
preloaded_screens = {}
for s in SCENES:
    path = s["img"]
    if os.path.exists(path):
        p_img = Image.open(path).convert("RGB")
        preloaded_screens[path] = p_img.resize((PHONE_W, PHONE_H), Image.Resampling.LANCZOS)

def draw_vector_check(draw, cx, cy, size=10, color=(255, 255, 255), width=3):
    # Draw crisp checkmark
    p1 = (cx - size * 0.5, cy)
    p2 = (cx - size * 0.1, cy + size * 0.45)
    p3 = (cx + size * 0.6, cy - size * 0.45)
    draw.line([p1, p2], fill=color, width=width)
    draw.line([p2, p3], fill=color, width=width)

def render_frame(frame_num):
    t = frame_num / FPS

    # Identify active scene
    scene = SCENES[0]
    for s in SCENES:
        if s["start"] <= t < s["end"]:
            scene = s
            break

    # Background canvas: Deep dark forest green with subtle gradient
    bg = Image.new("RGB", (WIDTH, HEIGHT), (7, 24, 16))
    draw = ImageDraw.Draw(bg)

    # Ambient radial gradient glows (smooth soft glow)
    glow_alpha = 0.5 + 0.2 * math.sin(t * 2.0)
    # Subtle top-left green aura
    draw.ellipse([(-200), (-200), 500, 500], fill=(12, 45, 30))
    # Subtle bottom-left glow
    draw.ellipse([(-100), (600), 700, 1400], fill=(10, 38, 26))

    # Top Brand Header Ribbon
    draw.line([(100, 72), (1820, 72)], fill=(24, 56, 40), width=1)
    draw.text((120, 32), "AGRISMART-BD", fill=(16, 185, 129), font=font_brand_title)
    draw.text((360, 36), "|  Precision Agriculture & Digital Farmer Support Platform", fill=(148, 163, 184), font=font_brand_sub)

    # Live Badge on Top Right
    draw.rounded_rectangle([1620, 30, 1820, 62], radius=16, fill=(16, 60, 38), outline=(16, 185, 129), width=1)
    # Small red pulse dot
    draw.ellipse([1636, 42, 1646, 52], fill=(239, 68, 68))
    draw.text((1656, 37), "35s APP DEMO", fill=(255, 255, 255), font=font_timeline)

    # Scene Tag Pill
    tag_x, tag_y = 120, 145
    tag_text = scene["tag"]
    draw.rounded_rectangle([tag_x, tag_y, tag_x + 330, tag_y + 36], radius=8, fill=(16, 52, 34), outline=(16, 185, 129), width=1)
    draw.text((tag_x + 16, tag_y + 8), tag_text, fill=(16, 185, 129), font=font_tag)

    # Main Scene Title
    draw.text((120, 205), scene["title"], fill=(255, 255, 255), font=font_title)

    # Subtitle
    draw.text((120, 280), scene["sub"], fill=(203, 213, 225), font=font_sub)

    # Bullet Feature Cards
    bullet_y = 355
    for b in scene["bullets"]:
        draw.rounded_rectangle([120, bullet_y, 980, bullet_y + 68], radius=12, fill=(13, 38, 27), outline=(28, 72, 50), width=1)
        # Green icon check circle
        draw.ellipse([142, bullet_y + 19, 172, bullet_y + 49], fill=(16, 185, 129))
        draw_vector_check(draw, 157, bullet_y + 34, size=10, color=(255, 255, 255), width=2)
        draw.text((190, bullet_y + 20), b, fill=(241, 245, 249), font=font_bullet)
        bullet_y += 86

    # Bottom Timeline Bar
    bar_x, bar_y, bar_w, bar_h = 120, 960, 860, 8
    draw.rounded_rectangle([bar_x, bar_y, bar_x + bar_w, bar_y + bar_h], radius=4, fill=(18, 44, 32))
    progress_w = int(bar_w * (t / DURATION))
    if progress_w > 0:
        draw.rounded_rectangle([bar_x, bar_y, bar_x + progress_w, bar_y + bar_h], radius=4, fill=(16, 185, 129))

    curr_sec = int(t)
    draw.text((bar_x, bar_y - 28), f"TIMELINE: 0:{curr_sec:02d} / 0:35  •  SCENE {SCENES.index(scene) + 1} OF 5", fill=(148, 163, 184), font=font_timeline)

    # Phone Mockup on Right Side
    phone_x = 1240
    bob_offset = int(math.sin(t * 1.8) * 8)
    phone_y = 125 + bob_offset

    # Deep drop shadow
    draw.rounded_rectangle([phone_x - 14, phone_y - 12, phone_x + 440 + 14, phone_y + 860 + 16], radius=44, fill=(2, 8, 5))
    # Phone titanium bezel
    draw.rounded_rectangle([phone_x, phone_y, phone_x + 440, phone_y + 860], radius=38, fill=(30, 41, 59), outline=(51, 65, 85), width=3)
    # Inner display rim
    draw.rounded_rectangle([phone_x + 10, phone_y + 10, phone_x + 430, phone_y + 850], radius=30, fill=(0, 0, 0))

    # Paste preloaded screen
    img_key = scene["img"]
    if img_key in preloaded_screens:
        bg.paste(preloaded_screens[img_key], (phone_x + 12, phone_y + 13))

    # Outro fade (last 0.8s)
    if t > 34.2:
        fade_alpha = int(((t - 34.2) / 0.8) * 255)
        fade_layer = Image.new("RGBA", (WIDTH, HEIGHT), (0, 0, 0, fade_alpha))
        bg = Image.alpha_composite(bg.convert("RGBA"), fade_layer).convert("RGB")

    return bg

def main():
    print("Starting video rendering pipeline...")
    start_time = time.time()

    cmd = [
        FFMPEG_PATH,
        "-y",
        "-f", "rawvideo",
        "-vcodec", "rawvideo",
        "-s", f"{WIDTH}x{HEIGHT}",
        "-pix_fmt", "rgb24",
        "-r", str(FPS),
        "-i", "-", # Stdin pipe
        "-i", AUDIO_PATH,
        "-c:v", "libx264",
        "-pix_fmt", "yuv420p",
        "-preset", "veryfast",
        "-crf", "18",
        "-c:a", "aac",
        "-b:a", "192k",
        "-t", "35.0",
        OUTPUT_VIDEO
    ]

    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)

    for i in range(TOTAL_FRAMES):
        frame = render_frame(i)
        proc.stdin.write(frame.tobytes())
        if i % 150 == 0:
            elapsed = time.time() - start_time
            print(f"Rendered {i}/{TOTAL_FRAMES} frames ({i/TOTAL_FRAMES*100:.1f}%) in {elapsed:.1f}s")

    proc.stdin.close()
    proc.wait()

    total_time = time.time() - start_time
    print(f"Finished rendering in {total_time:.1f}s! Video saved to: {OUTPUT_VIDEO}")
    if os.path.exists(OUTPUT_VIDEO):
        size_mb = os.path.getsize(OUTPUT_VIDEO) / (1024 * 1024)
        print(f"Video File Size: {size_mb:.2f} MB")

if __name__ == "__main__":
    main()

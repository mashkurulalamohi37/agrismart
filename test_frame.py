import math
from PIL import Image, ImageDraw, ImageFont

WIDTH = 1920
HEIGHT = 1080

def create_frame(t, scene_idx, scene_title, scene_tag, scene_sub, bullets, phone_img_path):
    # Background: deep organic forest gradient
    img = Image.new("RGB", (WIDTH, HEIGHT), (7, 26, 17))
    draw = ImageDraw.Draw(img)

    # Ambient radial gradient glows
    for r in range(400, 0, -20):
        alpha = int((400 - r) / 400 * 25)
        color = (16, 185, 129, alpha)
        # Subtle glowing orb on bottom left
        draw.ellipse([100 - r, 800 - r, 100 + r, 800 + r], fill=(16, 185, 129))

    # Top Brand Ribbon
    draw.line([(100, 70), (1820, 70)], fill=(30, 60, 45), width=1)

    # Fonts
    font_bold_lg = ImageFont.truetype("C:\\Windows\\Fonts\\segoeuib.ttf", 52)
    font_bold_md = ImageFont.truetype("C:\\Windows\\Fonts\\segoeuib.ttf", 26)
    font_bold_sm = ImageFont.truetype("C:\\Windows\\Fonts\\segoeuib.ttf", 18)
    font_reg = ImageFont.truetype("C:\\Windows\\Fonts\\segoeui.ttf", 22)
    font_tag = ImageFont.truetype("C:\\Windows\\Fonts\\segoeuib.ttf", 13)

    # Top Brand Bar
    draw.text((120, 32), "AGRISMART-BD", fill=(16, 185, 129), font=font_bold_md)
    draw.text((370, 38), "|  Precision Agriculture & Digital Farmer Platform", fill=(148, 163, 184), font=font_reg)

    # Scene Tag Pill
    tag_x, tag_y = 120, 160
    draw.rounded_rectangle([tag_x, tag_y, tag_x + 320, tag_y + 36], radius=8, fill=(16, 60, 38), outline=(16, 185, 129), width=1)
    draw.text((tag_x + 16, tag_y + 8), scene_tag.upper(), fill=(16, 185, 129), font=font_tag)

    # Main Scene Title
    draw.text((120, 220), scene_title, fill=(255, 255, 255), font=font_bold_lg)

    # Subtitle
    draw.text((120, 295), scene_sub, fill=(203, 213, 225), font=font_reg)

    # Bullet Feature Cards
    bullet_y = 370
    for b in bullets:
        draw.rounded_rectangle([120, bullet_y, 880, bullet_y + 64], radius=12, fill=(13, 38, 27), outline=(30, 75, 52), width=1)
        # Green icon check
        draw.ellipse([140, bullet_y + 20, 164, bullet_y + 44], fill=(16, 185, 129))
        draw.text((146, bullet_y + 22), "✓", fill=(255, 255, 255), font=font_bold_sm)
        draw.text((180, bullet_y + 19), b, fill=(241, 245, 249), font=font_reg)
        bullet_y += 84

    # Bottom Progress Bar / Timeline
    bar_x, bar_y, bar_w, bar_h = 120, 960, 760, 8
    draw.rounded_rectangle([bar_x, bar_y, bar_x + bar_w, bar_y + bar_h], radius=4, fill=(20, 45, 34))
    progress_w = int(bar_w * (t / 35.0))
    if progress_w > 0:
        draw.rounded_rectangle([bar_x, bar_y, bar_x + progress_w, bar_y + bar_h], radius=4, fill=(16, 185, 129))

    draw.text((bar_x, bar_y - 30), f"TIMELINE: {int(t):02d}s / 35s", fill=(148, 163, 184), font=font_tag)

    # Phone Mockup on Right Side
    # Phone frame dimensions: 440 x 860
    phone_x = 1140
    # Subtle bobbing animation
    bob_offset = int(math.sin(t * 1.5) * 6)
    phone_y = 120 + bob_offset

    # Phone outer shadow
    draw.rounded_rectangle([phone_x - 12, phone_y - 10, phone_x + 440 + 12, phone_y + 860 + 14], radius=42, fill=(2, 10, 6))
    # Phone outer bezel
    draw.rounded_rectangle([phone_x, phone_y, phone_x + 440, phone_y + 860], radius=38, fill=(30, 41, 59), outline=(51, 65, 85), width=3)
    # Phone screen bezel
    draw.rounded_rectangle([phone_x + 10, phone_y + 10, phone_x + 430, phone_y + 850], radius=30, fill=(0, 0, 0))

    # Paste phone screenshot
    try:
        screen_img = Image.open(phone_img_path)
        screen_img = screen_img.resize((416, 834), Image.Resampling.LANCZOS)
        img.paste(screen_img, (phone_x + 12, phone_y + 13))
    except Exception as e:
        print("Error pasting phone img:", e)

    return img

if __name__ == "__main__":
    frame = create_frame(
        t=10.0,
        scene_idx=1,
        scene_title="AI Crop Disease Doctor",
        scene_tag="Computer Vision Diagnostics",
        scene_sub="Point smartphone at infected leaves for instant diagnosis",
        bullets=[
            "96.4% Computer Vision Diagnostic Accuracy",
            "Rice Blast, Potato Late Blight & BLB Detection",
            "Targeted Chemical Dosages & Organic IPM Remedies"
        ],
        phone_img_path="video_assets/scene2_disease.png"
    )
    frame.save("frame_test.png")
    print("Saved frame_test.png")

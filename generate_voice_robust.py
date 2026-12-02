import asyncio
import os
import edge_tts

VOICE = "en-US-AndrewNeural"
OUTPUT_FILE = "voiceover_clean.mp3"

TEXT = (
    "Meet AgriSmart-BD — the AI-powered digital agriculture platform for Bangladesh. "
    "Using smartphone computer vision, farmers instantly diagnose crop diseases with ninety-six percent accuracy and get localized remedies. "
    "Real-time IoT sensors monitor soil moisture, pH, and nutrients, driving automated irrigation that saves thirty-four percent water. "
    "With hyperlocal weather alerts and a direct digital marketplace, farmers maximize crop yield and profit. "
    "AgriSmart-BD: Empowering farmers through smart technology."
)

async def run_edge():
    for attempt in range(3):
        try:
            print(f"Attempt {attempt + 1}...")
            comm = edge_tts.Communicate(TEXT, VOICE, rate="+2%")
            await comm.save(OUTPUT_FILE)
            if os.path.exists(OUTPUT_FILE) and os.path.getsize(OUTPUT_FILE) > 50000:
                print("Successfully saved edge-tts voiceover!")
                return True
        except Exception as e:
            print(f"Error on attempt {attempt + 1}: {e}")
            await asyncio.sleep(2)
    return False

if __name__ == "__main__":
    success = asyncio.run(run_edge())
    if not success:
        print("Falling back to powershell SAPI voice...")

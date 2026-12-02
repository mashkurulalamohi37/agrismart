import asyncio
import edge_tts

VOICE = "en-US-AndrewNeural"
OUTPUT_FILE = "voiceover_35s.mp3"

TEXT = (
    "Meet AgriSmart-BD — the AI-powered digital agriculture platform for Bangladesh. "
    "Using smartphone computer vision, farmers instantly diagnose crop diseases with ninety-six percent accuracy and get localized remedies. "
    "Real-time IoT sensors monitor soil moisture, pH, and nutrients, driving automated irrigation that saves thirty-four percent water. "
    "With hyperlocal weather alerts and a direct digital marketplace, farmers maximize crop yield and profit. "
    "AgriSmart-BD: Empowering farmers through smart technology."
)

async def main():
    # Adjust rate slightly so it delivers in ~31-33 seconds
    communicate = edge_tts.Communicate(TEXT, VOICE, rate="+3%")
    await communicate.save(OUTPUT_FILE)
    print("Generated 35s voiceover:", OUTPUT_FILE)

if __name__ == "__main__":
    asyncio.run(main())

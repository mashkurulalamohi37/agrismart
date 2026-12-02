import asyncio
import edge_tts

VOICE = "en-US-AndrewNeural"
OUTPUT_FILE = "voiceover_raw.mp3"

TEXT = (
    "Meet AgriSmart-BD — an AI-powered smart agriculture platform transforming digital farming in Bangladesh. "
    "Equipped with instant Computer Vision, farmers scan infected crop leaves to identify diseases with over ninety-six percent accuracy, receiving targeted remedies in Bangla and English. "
    "Real-time IoT sensors monitor soil moisture, pH, and nutrients, driving intelligent automated irrigation that cuts water waste by thirty-four percent. "
    "Hyperlocal DAE weather warnings and a direct digital marketplace empower smallholder farmers with fair market prices and climate resilience. "
    "From AI disease diagnosis to sustainable yields, AgriSmart-BD is empowering farmers through smart technology."
)

async def main():
    communicate = edge_tts.Communicate(TEXT, VOICE, rate="-2%")
    await communicate.save(OUTPUT_FILE)
    print("Voiceover generated successfully:", OUTPUT_FILE)

if __name__ == "__main__":
    asyncio.run(main())

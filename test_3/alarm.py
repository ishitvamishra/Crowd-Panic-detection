import subprocess
import platform
from pathlib import Path

# Global process handle (so only one alarm plays at a time)
current_alarm = None
BASE_DIR = Path(__file__).resolve().parent


def _play(file):
    global current_alarm
    # Stop previous alarm
    stop_alarm()

    sound_path = BASE_DIR / file
    if not sound_path.exists():
        print(f"Sound file not found: {sound_path}")
        return

    system = platform.system()

    if system == "Windows":
        import winsound
        try:
            winsound.PlaySound(str(sound_path), winsound.SND_FILENAME | winsound.SND_ASYNC)
        except Exception as e:
            print(f"Error playing sound: {e}")
    else:
        try:
            current_alarm = subprocess.Popen(
                ["aplay", "-q", str(sound_path)],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL
            )
        except Exception as e:
            print(f"Error playing sound: {e}")

def stop_alarm():
    global current_alarm
    if current_alarm and current_alarm.poll() is None:
        current_alarm.terminate()
    current_alarm = None

def beep():
    _play("beep.wav")  # Warning beep

def fast_beep():
    _play("alarm.wav")  # Same file, can change later if needed

def siren():
    _play("siren.wav")    # Panic siren


# MoirAI

I started MoirAI during my research internship at TELAB, University of Tehran. I wanted to understand what might help someone return to studying after a distraction. A learner might know exactly why they want to improve their English and still have trouble coming back to the reading.

My idea was to ask them to imagine one moment when their English would come in handy, like explaining their work at a conference. MoirAI turns that scene into a short first-person reminder and an image the learner can revisit while reading.

## How it works

1. Choose Persian or English and create an account.
2. The chatbot asks about your goal, when and where the scene happens, what you're doing, what's around you, who's there, and how you feel. You can edit or confirm the scene it writes from your answers.
3. MoirAI prepares the illustrated reminder. You can rate the conversation while the image is being generated.
4. Pick a PDF up to 30 MB and start reading. The file stays in the browser. If you refresh, choose the file again.
5. The reading companion schedules reminders at 10 and 20 minutes. The optional Chrome extension lets a reminder reach you when you're on another eligible tab.

## What changed along the way

My first version used a questionnaire. Three people tried it, and some found it hard or stressful to come up with a scene from the form alone. I broke it into a conversation with one question at a time and added editable suggestions for when someone got stuck. A later five-person pilot gave generally positive feedback on the experience. Whether the reminders help people return to reading was still an open question.

In the [research prototype](https://github.com/sarvvnaz/MoirAI-reactive), everyone read the same passage. The prototype assigns participants to receive either a personalized or a generic reminder, triggers cues after inactivity or tab switches, and logs whether participants return. In the reading companion, I kept the future-scene exercise and let people bring their own goals and PDFs. I took the fixed quiz, exam timer and study questionnaires out of the reading flow.

## Run locally

Use Python 3.12. FastAPI serves the bundled Flutter app and the API from the same address.

```bash
cd Backend
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install -r app/requirements.txt
cp .env.example app/.env
```

Set the signing secret and server-side model credentials in `app/.env`. For local SQLite, use `DEBUG_MODE=True`, `DATA_DIR=./data`, `DATA_PERSISTENT=false`, and `DATABASE_URL=sqlite:///./data/app.db`.

```bash
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

Open <http://127.0.0.1:8000>. If you change the Flutter screens, rebuild from `Backend/` with `PUB_OFFLINE=0 ./scripts/build_web.sh`. The current account flow supports one completed reading session.

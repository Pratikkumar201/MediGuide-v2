---
title: MediGuide
emoji: 💊
colorFrom: blue
colorTo: green
sdk: docker
app_port: 7860
pinned: false
---

# 💊 MediGuide — Your Personal AI Medication Assistant

**Capstone Project — Kaggle 5-Day AI Agents Intensive (with Google)**
**Track:** Concierge Agents

MediGuide is a multi-agent AI assistant, built on **Google's Agent Development Kit (ADK)** and **Gemini 2.0 Flash**, that helps people manage their medications, check drug safety, and track symptoms — all through natural conversation.

🔗 **Live demo:** [huggingface.co/spaces/pratikkumar1234/MediGuide-v2](https://huggingface.co/spaces/pratikkumar1234/MediGuide-v2)
🔗 **Source code:** [github.com/Pratikkumar201/MediGuide-v2](https://github.com/Pratikkumar201/MediGuide-v2)

---

## ✨ What it does

MediGuide is a personal medication concierge with three areas of expertise:

| Capability | What it lets you do |
|---|---|
| 💊 **Medication Schedule** | Add medications with dosage, frequency, and time of day; view your schedule for today |
| 🔍 **Drug Safety** | Look up drug info, warnings, and dosage guidance sourced live from the **OpenFDA API**; check interactions between two drugs |
| 📋 **Symptom Log** | Log daily symptoms with a severity score (1–10); get a summary of your recent symptom history |

Every drug-safety answer ends with a reminder to consult a doctor or pharmacist — MediGuide assists with information, it never replaces professional medical advice.

---

## 🧠 How it's built: multi-agent architecture

MediGuide uses a **hierarchical multi-agent pattern** in ADK — a single root orchestrator that routes each user message to the right specialist:

```
                     ┌─────────────────────┐
                     │   mediguide (root)   │
                     │  orchestrator agent  │
                     └──────────┬───────────┘
             before_agent_callback: sanitize input,
             enforce medical-topic guardrail, greet new users
                                 │
        ┌────────────────────────┼─────────────────────────┐
        ▼                        ▼                          ▼
┌───────────────────┐  ┌──────────────────┐      ┌────────────────────┐
│ medication_scheduler│  │     drug_qa      │      │  symptom_tracker   │
│  Agent               │  │     Agent         │      │     Agent          │
├───────────────────┤  ├──────────────────┤      ├────────────────────┤
│ add_medication       │  │ get_drug_info      │      │ log_symptom          │
│ get_medications       │  │ check_drug_        │      │ get_symptom_history   │
│ get_todays_schedule   │  │  interaction       │      │                     │
└───────────────────┘  └──────────────────┘      └────────────────────┘
                                 │
                         OpenFDA Drug Label API
```

**Guardrails, applied on every turn via a `before_agent_callback`:**
- **Prompt-injection stripping** — patterns like "ignore previous instructions" or "you are now..." are sanitized out of the raw input before it ever reaches the model.
- **Topic enforcement** — the agent only discusses medications, symptoms, and health; anything else is politely declined and redirected.
- **Audit logging** — every request is logged with a timestamp to `logs/audit.log`.

---

## 🛠️ Tech stack

- **[Google ADK](https://google.github.io/adk-docs/)** (`google-adk`) — multi-agent orchestration, tool-calling, session state
- **Gemini 2.0 Flash** (`google-genai`) — the LLM powering every agent, accessed via the Gemini Developer API (not Vertex AI)
- **[OpenFDA](https://open.fda.gov/apis/drug/label/)** — live drug label, warning, and interaction data
- **Gradio** — chat UI, deployed as a Hugging Face Docker Space
- **SQLite** — local persistence for medications and symptom logs
- **python-dotenv** — local secret management

---

## 🚀 Run it yourself

### Option A — Hugging Face Space (recommended)
Just visit the [live demo](https://huggingface.co/spaces/pratikkumar1234/MediGuide-v2) — no setup needed.

### Option B — Local

```bash
git clone https://github.com/Pratikkumar201/MediGuide-v2.git
cd MediGuide-v2

# Add your Gemini API key
cp .env.example .env
# then edit .env and set GEMINI_API_KEY=your_key_here
# get a key at https://aistudio.google.com/apikey

pip install -r requirements.txt
python app.py
```

The app will start at `http://127.0.0.1:7860`.

### Option C — Docker

```bash
docker build -t mediguide .
docker run -p 7860:7860 --env-file .env mediguide
```

---

## 📁 Project structure

```
mediguide/
├── app.py                  # Entry point — launches the Gradio UI
├── app/
│   ├── agent.py             # Multi-agent definitions, orchestration, guardrails
│   ├── gradio_ui.py         # Chat interface (3 tabs: Schedule / Safety / Symptoms)
│   ├── medication_tools.py  # add_medication, get_medications, get_todays_schedule
│   ├── openfda_tool.py      # get_drug_info, check_drug_interaction (OpenFDA API)
│   ├── security.py          # Input sanitization, topic guardrail, audit logging
│   └── fast_api_app.py      # Alternate FastAPI entry point
├── data/                    # SQLite database (medications, symptoms)
├── logs/                    # Audit log
├── tests/                   # Unit & integration tests
├── requirements.txt
├── Dockerfile
└── .env.example
```

---

## 🔒 Notes on safety & privacy

- No medical advice is given without a "consult your doctor" disclaimer.
- All input is sanitized for prompt-injection patterns before reaching the model.
- Off-topic requests are refused — MediGuide stays scoped to health and medication.
- Your `GEMINI_API_KEY` is never committed to source control (`.env` is gitignored); on the hosted Space it's stored as an encrypted secret.

---

## 📜 License

Apache License 2.0 — see source files for full header.

---

*Built for the Kaggle 5-Day AI Agents Intensive Capstone (Concierge Agents track), in partnership with Google.*

import os
from dotenv import load_dotenv
load_dotenv()

from google.adk.runners import Runner
from google.adk.sessions import InMemorySessionService
from google.genai import types
from app.agent import app as mediguide_app

session_service = InMemorySessionService()
runner = Runner(app=mediguide_app, session_service=session_service)

_session = session_service.create_session_sync(
    app_name="app",
    user_id="test_user",
    session_id="test_session",
)

new_message = types.Content(
    role="user",
    parts=[types.Part.from_text(text="Hello, what can you help me with?")],
)
events = runner.run(user_id="test_user", session_id="test_session", new_message=new_message)
for i, event in enumerate(events):
    print(f"--- Event {i} ---")
    print(f"  author: {event.author}")
    is_final = getattr(event, "is_final_response", "N/A")
    print(f"  is_final_response: {is_final}")
    if event.content and event.content.parts:
        for p in event.content.parts:
            if p.text:
                print(f"  text: {p.text[:150]}")
            else:
                print(f"  non-text part: {type(p)}")
    else:
        print("  no content")

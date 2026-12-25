# Quota pause

Keeps a long task alive when a subscription quota runs out. Pi waits before its next model request, then carries on in the same conversation. Tools that are already running finish normally.

- **Anthropic** (`anthropic`, Claude subscription login): pauses once any quota window that applies to the session's model reaches 97%, and resumes 10 minutes after that window resets. The numbers come from the headers of each response, so a new session makes one request before it can pause.
- **OpenAI** (`openai`, Sign in with ChatGPT): OpenAI reports no usage to Pi, so there is no 97% check. When a request is rejected because the limit is reached, Pi repeats it every 10 minutes until it goes through. Each rejected try stays visible in the transcript but is left out of the model's context.

Leave Pi open for it to resume. Escape aborts the waiting turn. `/quota-pause off` continues at once and turns pausing off for the session; `/quota-pause on` turns it back on.

Background subagents load this extension too. Foreground subagents (`async: false`) don't load the extensions in this folder, so they don't pause. A subagent's own `timeoutMs` keeps running during a pause.

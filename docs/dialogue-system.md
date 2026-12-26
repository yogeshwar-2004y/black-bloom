# Audience and conversations

Dialogue owns pages, choice, direction latch and a finished signal. Each page has a name, text and optional response array. The HUD draws the NPC illustration from the same atlas. Confirm or interact advances. Up and down select a reply. Cancel exits without credit. Both audience answers reveal the same facts in different words.

The pause layer handles input while the scene tree is paused and consumes dialogue events before they can trigger jump. Start opens pause above the conversation. Resume keeps gameplay frozen until the conversation closes. Queen gestures and the HUD continue to update.

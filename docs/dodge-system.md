# Defensive dodge

East face button or Shift buffers one request for 0.10 s. On the ground, direction follows the horizontal input or the current facing. The burst runs at 420 px/s for 0.28 s with protection for the first 0.18 s and recovery of 0.35 s. Tune the four exported parameters on Dodge. Holding the button does not repeat. Simultaneous jump or sword requests take priority. Active combos, stun and airborne states prevent a new burst.

Movement uses move_and_slide against the existing colliders. Player physics precedes enemy hit evaluation in both encounters. Time the burst just before a strike. The short afterimage uses the approved turn and crouch keys. A dedicated drawn dodge cycle remains a production task.

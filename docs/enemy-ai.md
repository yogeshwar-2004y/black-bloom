# Bloom-Touched Stalker

The jackal-like silhouette, curled briar tail and red leaf mane identify this 48 HP predator. Select Dark Forest, advance to the right and watch for its raised head. Interact after the death animation begins to enter the Lotus Sanctum.

## State flow

IDLE lasts 0.60 s. PATROL travels between x 648 and 986 at 58 px/s on a bounded solid floor. Both states detect within 400 px horizontally. ALERT holds for 0.42 s. CHASE advances at 128 px/s and returns to PATROL beyond 510 px. Within 108 px, ATTACK_TELEGRAPH locks facing for 0.56 s. ATTACK lunges at 310 px/s for 0.20 s. ATTACK_RECOVERY waits 0.72 s before CHASE.

The directional attack spans −27 to 80 px relative to the moving origin, below 55 px elevation. First contact consumes the attempt, including if evaded. A hit deals 14 damage and 260 px/s knockback. Touching the idle animal is safe. A sword hit interrupts into HURT for 0.12 s, then STAGGER for 0.26 s before CHASE. At zero HP, DEATH disables the receiver and ends AI. The flat arena has solid end walls and no pits. Other terrain would need edge sensing.

The nine original illustrated poses in assets/characters/forest/stalker.png are temporary animation keys. The presentation script reuses poses for recovery, breathing, recoil and alert. Production work includes additional stride, anticipation, follow-through and collapse frames plus ground registration checks.

![Lunge](phase3/bb-LiveLunge.png)

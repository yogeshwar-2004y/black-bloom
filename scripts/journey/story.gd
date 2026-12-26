extends RefCounted

# Story progress records shared events rather than accumulating points.
const PAGES := {
	"departure":[["Chola Queen","I left the seal with the physician. If our wells share a source, my duty lies upstream."],["Arulvendan","The priest drew the road on a palm leaf. Beyond the river he left it blank."],["Chola Queen","Then there is room for two hands on the map. Lead on."]],
	"road":[["Chola Queen","You count the tamarind trees. Why?"],["Arulvendan","As a boy I could run from one to the next without breathing. My sister always beat me."],["Arulvendan","Now she cannot cross the yard. I keep thinking how much time a tree costs."],["Chola Queen","Show me how fast she ran."]],
	"wood":[["Arulvendan","Take my wrist. That stone turns under your weight."],["Chola Queen","Steady. Now let me hold the branch for you."]],
	"river":[["Chola Queen","You watch the shoals. I’ll steer with the pole."],["Arulvendan","You’ve done this before."],["Chola Queen","Once a year the court lets me bless a boat. I used to keep it until dusk."]],
	"coast":[["Chola Queen","In the palace, even my silence is recorded. Here I could sit beside you for an hour and no one would ask what I meant."],["Arulvendan","An hour sounds good. I’m afraid to sleep. In my dreams I bring the flower home a day too late."],["Chola Queen","Rest while I mend the sail. I promise to wake you."]],
	"shore":[["Arulvendan","Your hands are cut. Here, take the end of my scarf."],["Chola Queen","You held that broken mast long after I had the rope. Were you frightened?"],["Arulvendan","I was listening for your voice. For a moment I couldn’t hear it."],["Chola Queen","I was calling your name. Sit with me until the shaking stops. Then we climb."]],
	"ridge":[["Chola Queen","When we reach your village, will you show me those trees?"],["Arulvendan","My sister will make you race."],["Chola Queen","Good. I intend to win."]],
	"gate":[["Chola Queen","I can ask the keepers for passage at dawn. After that, no seal obliges me to stay."],["Arulvendan","Then I’ll ask you myself. When our wells are clear, will you walk home with me again?"],["Chola Queen","Yes. And when I return to my court, come with me. I want you there on the ordinary days."],["Arulvendan","On the ordinary days, then. Give me your hand."]]
}
var seen := {}
var pending := ""

func start(id: String,dialogue) -> void:
	pending = id
	dialogue.begin(PAGES[id].duplicate(true),1)

func finish(result: int) -> void:
	if result==1: seen[pending] = true
	pending = ""

extends RefCounted

signal completed(mission: int)
const GOALS := [
	"Follow the road east to the tiger standard",
	"Speak to the checkpoint sentry",
	"Ask the garland seller in the eastern market",
	"Cross the fort and reach the lotus gardens",
	"Seek the physician at the palace gate",
	"Tell the Queen why you crossed the border",
	"West • Draw water from the raised garden cistern",
	"East • Take the sealed cup to the Queen",
	"East • Open the lotus gate beneath the roots",
	"Follow the Queen onto the royal road"]
const TRUST := ["Unknown","Suspicious","Curious","Trusting","Ally"]
const TRUST_BY_STAGE := [0,1,1,1,1,1,2,3,4,4]
var stage := 0
var trust := 0
var notice := 0.0

func advance(expected: int) -> void:
	if expected!=stage or stage>=9:
		return
	stage += 1
	trust = TRUST_BY_STAGE[stage]
	notice = 2.4
	completed.emit(stage)

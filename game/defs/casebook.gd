extends RefCounted
## The index is the order on the case board. All evidence and answers belong to the
## corresponding investigation. Locations, encounters and objectives live in level files.

const GIRLS := ["rina", "sumi", "momo"]
const TRICKS := {
	"rina": "Dash twice. Line up targets for piercing ink.",
	"sumi": "Stun nearby foes. Shoot up close for a full flash.",
	"momo": "Drop a shield. Aim near a foe to guide your coins."
}
const INTERVIEWS := {
	"lark": ["Where did you get the jewels?", "In a biscuit tin from my grandfather's attic. The label said ‘Witness Stones.’ I thought that was the biscuit company."],
	"pipette": ["Did you see anybody else?", "Just a strip of film limping down the corridor. It had my hall pass. I'm the one who got written up."],
	"velvet": ["Who booked the preview?", "A scrap of film in a white coat. The Cut. Wanted his name above the title. I told him he'd have to bring his own ladder."]
}
const ASIDES := {
	"lark": {"sumi": "Try the photo booth. Something in there blinked at me. Cameras aren't supposed to do that.", "momo": "Three missing jewels. Two front-page columns. One chance to expense the bus fare."},
	"club": {"rina": "I interviewed the microphone. Off the record, of course.", "momo": "If we find the missing minute, I vote we add it to lunch."},
	"starling": {"rina": "I got us a press screening. Small print says we have to survive it.", "sumi": "A camera adds ten pounds. This one added a mustache and a mortgage."}
}
const STAGES := [
	{"id": "lark", "lead": "rina", "title": "A Hole in the Afternoon", "place": "Lark & Son Jewelers", "day": true,
	 "brief": "Three jewels vanished in broad daylight. The police are looking for a key. Our school paper has until homeroom to find a better theory.",
	 "question": "How did the thief get through the glass?",
	 "clues": {
		"lark": ["Mr. Lark", "Who had a key?", "Only me. I was gluing price tags to my thumb. Then the booth flashed, all three stones vanished and my shadow kept putting on price tags.", "Only the owner has a key. The theft coincided with a flash."],
		"case": ["Velvet case", "Rina", "Seals intact, no scratches. Three little hollows in the velvet. The sunlight stops at each one, just like there's still a stone here.", "Unbroken seal. The jewels left their shadows behind."],
		"booth": ["Photo booth", "Sumi", "This strip shows a hand reaching into the case. In the next frame it's holding the jewels. The last frame is wet. Mind the ink!", "A hand and the missing jewels appear inside a fresh photo."]},
	 "answers": [["A locksmith picked the lock.", "A pick might fool a lock. What would it do to the paper seal?"], ["The flash pulled the jewels into a photograph.", ""], ["Mr. Lark hid them before opening.", "The booth caught the stones moving while Mr. Lark was at the counter."]],
	 "solved": "The thief is still in that photograph. Our press passes won't get us in there, but the drama club left us a sheet of magic mustaches.",
	 "quip": "The biggest scoop of my career. My last one was ice cream."},
	{"id": "alley", "lead": "rina", "title": "Flash Alley", "place": "Inside the photograph",
	 "quip": "The city smelled of wet pavement and strawberry lip balm.",
	 "brief": "Punch through the Cutouts guarding the negative. Follow the alley to the darkroom once the street is clear.",
	 "result": "A darkroom full of stolen afternoons. Lark's receipt says the ruby is one of the lost Witness Stones. It remembers everything the city saw. Specs, you're up."},
	{"id": "prints", "lead": "sumi", "title": "Prints Charming", "place": "The darkroom",
	 "quip": "My contact had gone missing. Luckily I had my glasses.",
	 "brief": "Shoot both enlargers from a safe distance. They keep printing copies of the ruby's last memory. Take the original out the back.",
	 "result": "The Ruby of Sight shows our school announcer mouthing the same word over and over. No sound. I read lips. She's saying “HELP.” Or possibly “KELP.”"},
	{"id": "club", "lead": "sumi", "title": "Dead Air Club", "place": "Bellflower High", "day": true,
	 "brief": "The ruby points to our school radio club. The announcer swears she heard her own show before she went on air. Locate the stolen sound.",
	 "question": "Which source played the missing minute?",
	 "clues": {
		"pipette": ["Pia, radio club", "What was on the air?", "My voice said “Help!” at 3:14. I was in the lunch line until 3:15. I ran here and yelled “Help!” We have a very small vocabulary under pressure.", "Pia heard her own future distress call at 3:14."],
		"log": ["Broadcast log", "Momo", "3:14. Microphones off. Turntable B live. At 3:15, someone charged the club for a minute of silence. We're appealing.", "Only turntable B was live at 3:14."],
		"record": ["Blue record", "Sumi", "The A side is our school song. The B side has a fresh groove running from the center OUT. There's sapphire dust where the needle stopped.", "The sapphire scratched a reversed groove into the B side."]},
	 "answers": [["Pia's microphone was left on.", "Check the switches in the log. Which input was actually live?"], ["The school song on side A.", "Check the direction of the fresh groove. Which side is running backward?"], ["The sapphire played side B backward.", ""]],
	 "solved": "The Sapphire of Sound played Pia's voice before she spoke. Momo, take the B side. If you hear a saxophone, that's me breathing through this thing.",
	 "quip": "Pia sounds nervous. I would too if my echo answered first."},
	{"id": "stacks", "lead": "momo", "title": "The B Side", "place": "Record exchange",
	 "quip": "The city had a lot of brass. I had exactly one coin purse.",
	 "brief": "Find the studio pass in the stacks. Walk up to the marked door, then clear the recording booth and head for the transmitter.",
	 "result": "The invoice is signed “The Cut.” He's buying up every second of air time before midnight. I stopped payment. You'd think he'd be grateful for the overdraft protection."},
	{"id": "signal", "lead": "rina", "title": "Please Hold", "place": "Bellflower Radio",
	 "quip": "I had a face for radio. The mustache had other ideas.",
	 "brief": "Press E at the transmitter. Stay within six meters and keep the feed live while Sumi records the sapphire. Watch both wings.",
	 "result": "The sapphire plays a voice from a century ago. “Every witness gets a free seat at the Starling. On my word.” That's the Cut. And I have three student IDs."},
	{"id": "starling", "lead": "momo", "title": "Admit Three", "place": "Starling Cinema", "day": true,
	 "brief": "The last jewel binds a promise. The Cut wants one last chance to edit his out. Work out where to catch him before the print is sealed.",
	 "question": "Which screening can the Cut still change?",
	 "clues": {
		"velvet": ["Velvet, head usher", "Who can edit a film here?", "Once a paying customer sees a reel, its ending sets like cement. That's why I always see a movie twice. The second time I can relax.", "A paid screening locks the ending forever."],
		"stub": ["Ticket window", "Momo", "Matinee, sold out. Evening show, one paid seat. Midnight, three seats issued, zero sales. Complimentary tickets. I love that word.", "Only the midnight audience got in for free."],
		"bill": ["Playbill", "Rina", "Same movie, three different reels. Someone penciled our names beside the midnight preview in amber dust. They even spelled mine right.", "Three separate prints. The amber marks our midnight preview."]},
	 "answers": [["The midnight preview.", ""], ["The empty-looking evening show.", "Even one paying customer seals the ending. Check the sales slip."], ["The sold-out matinee.", "The matinee had a house full of paying witnesses. Look for free tickets."]],
	 "solved": "Midnight. He promised free seats so the ending would stay loose. Sumi, get us past the ushers. I'll bring a coin. And our own ending.",
	 "quip": "Three free seats and a bill for the whole city. Clever."},
	{"id": "reels", "lead": "sumi", "title": "Reel Trouble", "place": "The Starling stalls",
	 "quip": "They told me to shoot in low light. I took that very literally.",
	 "brief": "Destroy the three splicers before the Cut can snip his promise out of the film. Break through the last row of seats and reach the projection room.",
	 "result": "The Cut is a scrap of film. A hundred years on the cutting room floor. He stole sight, sound and the power of a promise so he could edit out every witness in town."},
	{"id": "final", "lead": "momo", "title": "The Final Cut", "place": "The midnight preview",
	 "quip": "They say money talks. Tonight I'm calling my star witness.",
	 "brief": "Bring down the Cut. Take the Amber of Oaths back to the screen so he has to honor his promise to every witness in Bellflower.",
	 "result": "I played his promise on our little school recorder. The amber made him let the whole town in. Then I paid one cent for my seat. He can't change the ending now."}
]

const ENDING := [
	["rina", "We gave Mr. Lark back the stones. He gave us a receipt for three miracles and a small bottle of glue remover."],
	["sumi", "The Cut got a credit after all. We ran his uncut confession on page one. With a very flattering photograph."],
	["momo", "Expenses came to one cent. The mustaches were on loan. Whoever returned mine with a noodle stuck in it owes the drama club an apology."]
]

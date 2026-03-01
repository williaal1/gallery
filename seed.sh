#!/bin/bash
# Seed Gallery with 64 creative users and posts
API="https://gallery.alextwilliams01.workers.dev"
PASS="seedling2026"

seed() {
  local user="$1" display="$2" handle="$3" bio="$4" post="$5"

  # Create account
  TOKEN=$(curl -s -X POST "$API/api/join" \
    -H 'Content-Type: application/json' \
    -d "{\"username\":\"$user\",\"password\":\"$PASS\"}" | python3 -c "import sys,json;print(json.load(sys.stdin).get('token',''))" 2>/dev/null)

  if [ -z "$TOKEN" ]; then
    echo "FAIL: $user"
    return
  fi

  AUTH="Authorization: Bearer $TOKEN"

  # Update profile
  curl -s -X PATCH "$API/api/profile" \
    -H "$AUTH" -H 'Content-Type: application/json' \
    -d "{\"handle\":\"$handle\",\"display_name\":\"$display\",\"bio\":\"$bio\"}" > /dev/null

  # Post
  curl -s -X POST "$API/api/post" \
    -H "$AUTH" -H 'Content-Type: application/json' \
    --data-raw "{\"text\":\"$post\"}" > /dev/null

  local len=${#post}
  echo "OK: @$handle ($len chars)"
}

echo "Seeding Gallery with 64 users..."
echo ""

# === TINY (1-15 chars) — these will be HUGE on screen ===
seed "u01" "Moth" "moth" "night flyer" "hi"
seed "u02" "Pebble" "pebble" "" "no"
seed "u03" "Rain" "rain" "water" "it rained"
seed "u04" "Null" "null" "void pointer" "0"
seed "u05" "Fern" "fern" "photosynthesis" "still here"
seed "u06" "Dusk" "dusk" "" "almost dark"
seed "u07" "Lichen" "lichen" "on the rock" "slowly"
seed "u08" "Quartz" "quartz" "mineral" "clear today"

# === SHORT (16-48 chars) — headlines ===
seed "u09" "Compass" "compass" "finding north" "the coffee is perfect today"
seed "u10" "Marginal Notes" "marginalnotes" "annotator" "someone left a book on the train"
seed "u11" "Tidal" "tidal" "coastal" "the sea does not care about your plans"
seed "u12" "Paperweight" "paperweight" "holding things down" "every window in this building is open"
seed "u13" "Stonecut" "stonecut" "typography" "kerning is a form of caring"
seed "u14" "Glass Hour" "glasshour" "time collector" "three hours until the thing happens"
seed "u15" "Lampblack" "lampblack" "pigment" "the museum was empty except for me"
seed "u16" "Oak Table" "oaktable" "furniture studies" "sat at the same table for eleven years"

# === MEDIUM-SHORT (49-96 chars) — subheadlines ===
seed "u17" "Fieldwork" "fieldwork" "observations from the ground" "walked four miles before breakfast and saw a fox standing in the middle of the road"
seed "u18" "Understory" "understory" "what grows beneath" "the fridge is empty again which means it is time to make something out of nothing"
seed "u19" "Vapor" "vapor" "" "there is a particular kind of silence that only happens in parking garages at 2am"
seed "u20" "Pencil Case" "pencilcase" "school supplies" "lost my favorite pen and honestly the grief is real and i am not being dramatic about it"
seed "u21" "Switchgrass" "switchgrass" "prairie restoration" "the birds came back to the field behind the house after we stopped mowing it last spring"
seed "u22" "Plotline" "plotline" "narrative structures" "reading three books at once and they are starting to merge into one very confusing story"
seed "u23" "Thermos" "thermos" "keeping things warm" "my grandmother called and talked for forty minutes about her neighbor's dog and it was perfect"
seed "u24" "Wire" "wire" "connections" "every cable behind my desk is a small record of a decision i made and then forgot about"

# === MEDIUM (97-160 chars) — deck text ===
seed "u25" "Almanac" "almanac" "seasonal observations" "planted tomatoes too early again. every year i think this will be the year i learn patience and every year the frost proves otherwise. the soil knows."
seed "u26" "Basecamp" "basecamp" "somewhere between here and there" "the trail was closed so we made our own path through the woods and came out on a road we did not recognize. walked two miles the wrong way before we figured it out."
seed "u27" "Carrel" "carrel" "library science" "found a margin note in a library book that said simply i disagree and i have spent the rest of the day wondering what they disagreed with. there is no way to know."
seed "u28" "Draft Horse" "drafthorse" "slow and steady" "everyone is in such a hurry. i watched a man sprint to catch a bus that was not even his bus. he got on anyway. i think about him constantly. where did he end up."
seed "u29" "Envelope" "envelope" "correspondence" "wrote a letter by hand for the first time in years. my handwriting has gotten worse but the act of it has gotten better. there is something to slowing down enough to misspell."
seed "u30" "Foghorn" "foghorn" "warning systems" "the power went out for six hours and we sat around and talked like it was 1987. when the lights came back on everyone went to their separate rooms."
seed "u31" "Grain Elevator" "grainelevator" "storage architecture" "drove past the old grain elevator on highway 9 and it is still standing. everything around it is a strip mall now but that concrete cylinder refuses."
seed "u32" "Half Note" "halfnote" "music theory" "spent the morning trying to learn a song by ear and realized i have been hearing the chord wrong for fifteen years. the real version is sadder."

# === MEDIUM-LONG (161-256 chars) — transitional ===
seed "u33" "Index Card" "indexcard" "organized thoughts" "started keeping an index card in my pocket to write down things i notice. today: the sound a crosswalk makes when it changes, the exact color of rust on the fire escape outside the laundromat, and the way pigeons walk like they are late for something important."
seed "u34" "Jetty" "jetty" "structures extending into water" "the pier is rotting from the inside out and the city council voted to tear it down next spring. everyone has an opinion about this. mine is that some things should be allowed to fall apart gracefully instead of being disappeared by a committee and a budget line item."
seed "u35" "Kiln" "kiln" "ceramics and heat" "made a bowl that cracked in the kiln and my teacher said the crack was the most interesting thing about it. i am still deciding if that was a compliment or a very sophisticated insult. either way i am keeping the bowl. it holds oranges now and looks fine."
seed "u36" "Ledger" "ledger" "keeping accounts" "balanced my budget for the first time in three months and the results are not great. but there is something clarifying about seeing all the small choices laid out in a column. every coffee every impulse every subscription i forgot about. a portrait in transactions."
seed "u37" "Milkweed" "milkweed" "monarch habitat" "the monarchs came through last week. just three of them in the garden but it felt like an event. we planted that milkweed two years ago and almost pulled it up when it looked dead in january. patience again. everything worthwhile in the garden teaches the same lesson."
seed "u38" "Notch" "notch" "marks and measures" "cut a notch in the doorframe for my daughter's height. she is four feet two inches now which is tall enough to ride everything at the fair. she was more excited about the notch than about the fair. proof of growing is its own kind of thrill when you are seven."
seed "u39" "Oriel" "oriel" "windows that project" "the apartment has a bay window that catches the morning light in a way that makes the whole room gold for about twenty minutes around 7:15am. i set my alarm for this. some people think this is ridiculous. those people have not seen the light."
seed "u40" "Plumb Line" "plumbline" "true vertical" "hung a shelf today and it is not level. i can see it from the couch. everyone else says it looks fine but i know the truth and i will know it every time i look at that shelf for as long as i live in this apartment. this is what it means to care about things."

# === LONG (257-384 chars) — body text, getting smaller ===
seed "u41" "Quoin" "quoin" "cornerstones" "there is a building downtown where the cornerstone says 1923 and if you look closely you can see a handprint in the concrete. someone a hundred years ago pressed their hand into wet cement and left a mark that outlasted everything they ever said or wrote or thought they would be remembered for. i think about this every time someone talks about legacy. your legacy might just be a handprint. and honestly that is more than most of us get."
seed "u42" "Rafter" "rafter" "roof structures" "helped my uncle replace the rafters in his barn this weekend. the old wood was oak and it had been up there since 1961. we could see the pencil marks where someone had measured and cut. my uncle said that was probably his father. we stood there looking at pencil marks made by a dead man and neither of us said anything for a while. then we started measuring the new boards. the pencil marks will be ours now. maybe someone will stand here in sixty years and think about us."
seed "u43" "Sextant" "sextant" "celestial navigation" "learned that the word disaster literally means bad star. dis-aster. which means every catastrophe is etymologically just a matter of astronomy going wrong. i told this to my friend who is going through a divorce and she said that actually does make her feel better. sometimes knowing the origin of the word for your pain makes the pain feel like it belongs to a longer story. not smaller. but situated."
seed "u44" "Trowel" "trowel" "garden tools" "spring cleaning the garden beds and found a trowel i lost last october buried under six inches of leaves and decomposition. it was rusted but still good. there is a metaphor here about things you lose coming back to you changed but functional and i am choosing not to make it because the trowel is just a trowel and sometimes a garden is just a garden and that is enough."
seed "u45" "Upholstery" "upholstery" "covering and recovering" "reupholstered the dining room chairs in a blue fabric that my partner chose. the old fabric was something we picked together twelve years ago when we had no money and bad taste. the new fabric is better in every way but i felt a small grief pulling the old stuff off. the staples underneath were original. someone in a factory put those in before we ever sat down. layers of intention under everything we touch."
seed "u46" "Vernier" "vernier" "precision measurement" "my grandfather had a vernier caliper that he kept in a leather case in his desk drawer. he could measure anything to a hundredth of a millimeter. when he died we found the case and inside was the caliper and a piece of paper that said for measuring what matters. i do not know what he was measuring. i keep the caliper in my own desk now. i have never used it. but i know exactly where it is."
seed "u47" "Wicket" "wicket" "small gates" "there is a gate at the end of our street that leads to a path that leads to the river. the gate has been broken for three years and the city will not fix it so someone tied it shut with a piece of rope. every morning i untie the rope and walk through and every evening someone ties it back. we have never met. we have a relationship built entirely on knots."
seed "u48" "Xerograph" "xerograph" "dry copies" "found a photocopy of a photocopy of a poem in a used book. the text is barely legible now, degraded through generations of xeroxing. but i can make out the last line: we were here and it was enough. i do not know who wrote it or who copied it or who copied the copy. but someone thought it was worth preserving badly rather than not at all. there is something to that."

# === VERY LONG (385-512 chars) — body text, smallest font ===
seed "u49" "Yardarm" "yardarm" "nautical crossbeams" "the expression the sun is over the yardarm means it is late enough in the day to start drinking. the yardarm is a beam on a sailing ship and when the sun cleared it that meant the morning watch was over. i learned this from a bartender in portland who had never been on a boat. knowledge travels strange paths. he learned it from a crossword puzzle. i learned it from him. you are learning it from me. and none of us has ever seen a yardarm. the sun clears an imaginary beam and we pour a drink."
seed "u50" "Zenith" "zenith" "highest point" "watched the ISS pass over the house tonight. it takes about four minutes to cross the sky and in those four minutes i thought about the six people inside it going seventeen thousand miles per hour while i stood in my yard holding a mug of tea going zero miles per hour. the difference between us is almost entirely a matter of fuel and luck and the particular sequence of decisions that led them up and me here. the station reached its zenith directly overhead and for one second we shared the same vertical line."
seed "u51" "Azimuth" "azimuth" "horizontal angles" "my neighbor has a telescope and on clear nights he sits on his porch and looks at things i cannot see. i asked him once what he was looking at and he said saturn. i said what does it look like and he said exactly like the pictures. i found this disappointing and then i found my disappointment disappointing. what did i want him to say. that it looked different than expected. that the pictures were wrong. i wanted surprise but the universe is not obligated to surprise me. saturn looks like saturn."
seed "u52" "Ballast" "ballast" "weight for stability" "carried a bag of rocks home from the beach because they were smooth and perfect and now they sit on the windowsill looking like ordinary rocks because they are ordinary rocks that happened to be wet when i fell in love with them. this is a thing that keeps happening to me with objects and also with ideas. they are so much better in context. remove them from the beach or the conversation and they become what they always were. the magic was in the finding not the keeping. i keep them anyway."
seed "u53" "Cairn" "cairn" "stacked stones" "the trail had cairns marking the path above treeline where there is no trail just rock and each cairn was built by someone who walked this way before and thought i should help the next person. no one asked them to do it. no one thanked them. the cairns just appear and they work and the whole system depends on strangers caring about strangers they will never meet. this is the best argument for civilization i have encountered. not the buildings or the laws but the small piles of rocks that say this way."
seed "u54" "Dowel" "dowel" "wooden joining pins" "built a bookshelf using only dowel joints because i wanted to prove i could do it without screws. it took four weekends and the result is a bookshelf that is slightly worse than one i could have built with screws in an afternoon. but i know how the joints work now. i understand the wood in a way i did not before. the bookshelf holds eleven books and a small plant. it will outlast me. probably. unless someone leans on it too hard in which case the dowels will fail and the books will remember gravity."
seed "u55" "Escarpment" "escarpment" "steep slopes" "drove along the escarpment at sunset and pulled over at a lookout where you can see three counties. there was one other car. a woman was sitting on the hood eating an apple and looking at the view. we did not speak. we just looked at the same thing from ten feet apart for about fifteen minutes. then she finished her apple and drove away and i drove away and we will never see each other again. but for fifteen minutes we agreed on something. the valley was worth stopping for. that is a kind of communion."
seed "u56" "Flume" "flume" "water channels" "the old mill flume still carries water even though the mill burned down in 1974. the water just goes where it has always gone because no one told it to stop. it pours into a concrete channel and then into the creek and the creek goes to the river and the river goes to the sea. the mill is gone but its plumbing works perfectly. i think there is something important here about the difference between purpose and function. the flume has lost its purpose but not its function. it carries water. it does not ask why."
seed "u57" "Gusset" "gusset" "reinforcing fabric" "mended my favorite jacket for the third time. the elbows are more patch than original now. my mother would say just buy a new one but she also wore the same cardigan for twenty-two years so i know where i got this from. the jacket cost forty dollars in 2019 and i have spent maybe fifteen dollars in thread and patches keeping it alive. the economics do not make sense but economics is not the point. the point is that this jacket knows my shape. a new one would not."
seed "u58" "Hasp" "hasp" "clasp for padlocks" "the shed has a hasp but no padlock. it has had no padlock for as long as i can remember. the hasp is purely decorative at this point. a gesture toward security. inside the shed: a lawnmower from 2003 a bag of potting soil three folding chairs and a box labeled christmas that contains easter decorations. no one is going to steal any of this. the hasp knows. it hangs there open. a door that says i could be locked but why."

# === FILL remaining to 64 with medium variety ===
seed "u59" "Intaglio" "intaglio" "incised printing" "pressed flowers in a book ten years ago and found them today. they are flat and brown and still smell faintly of the field where i picked them."
seed "u60" "Joist" "joist" "floor support beams" "the floor creaks in the hallway and i know exactly which board. third from the left. it has creaked since we moved in. i step on it on purpose now. good morning house."
seed "u61" "Kerf" "kerf" "width of a saw cut" "every cut removes material. the saw blade is not infinitely thin. there is always loss in the act of dividing. the kerf is the word for what disappears."
seed "u62" "Lintel" "lintel" "beam above a door" "stood in a doorway during the earthquake because my mother told me to when i was six. the building was fine. the doorway was unnecessary. but i felt safe."
seed "u63" "Mullion" "mullion" "window dividers" "counted the panes in the window at the coffee shop. thirty-six. six by six. each one a slightly different version of the street outside."
seed "u64" "Newel" "newel" "post at stair base" "hold the newel post at the bottom of the stairs every time i pass it. twenty years of hands have worn the wood smooth. mine are just the latest."

echo ""
echo "Done. 64 users seeded."

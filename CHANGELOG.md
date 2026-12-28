# Changelog

Versions follow MAJOR.MINOR.PATCH. MAJOR changes rarely; MINOR changes with
breaking changes or important features; PATCH changes with small features
and fixes. Each release has a section here, and the release workflow copies
that section into the GitHub release notes.

## Unreleased

- The data is kept in an SQLite database instead of one JSON file. Changes made at the same moment are saved one after the other, each one whole or not at all, and a finished workout is added without writing the whole history again. A checked copy follows every save: if the database gets damaged, the app starts again from the copy by itself. The data already on the phone moves at the first launch, and its old file stays where it is. Exported files are the same as before, and the older ones can still be restored.
- The exercise list starts with the ones people look for: first your own, those in your routines and those done in the last two months, then the 94 most common, a few for each muscle, then all the others by name. The list of the common ones is chosen by hand: the app does not measure what people do. Beside the number of exercises, "Più comuni" can be changed to "A-Z", and the choice stays.
- Three exercises have a clearer name: "Split squat con manubri" is now "Split squat bulgaro con manubri", and the one-leg split squat on the Smith machine is "Split squat bulgaro al multipower", in every language. "Air bike", which sounded like an exercise bike, is "Crunch a bicicletta" ("Bicycle Crunch" in English).
- A new look, in progress. The app is now blue, on an almost black ground with a hint of the same colour, and rests are violet. Rings go from mint to blue, and full buttons are a little blended. The icon and the launch screen have the same ring as before, in the new colours. In Profilo, "Colore" can turn the app pink, with a ground of its own and blue rests: whoever had chosen pink keeps it.
- The workout has a new screen. The ring of a timed set or a rest is turned with a finger, like a kitchen timer: back for more time, on for less, with one notch every 5 seconds, or more when the time is long. The time stands still under the finger, and a touch alone changes nothing. It takes the place of − and + for the time, and of "+30 s" in a rest; a screen reader changes it like any slider. The ring is in the same place and as large in every set. Drawing, name, last time and record are in one card, and a light at the bottom rises as the set goes on.
- Settimana has a new screen, and the routines are in it. The ring of the workout, in the same place, has the letters of the days inside: a finger on it chooses the day, and what there is to do is under it. The day's routines come first, then all the others, each with the button to start it whatever the day: the plan stays as it is. "Cambia le routine di..." opens under the ring, on the same page: + and − for the routines, every week or this one only, one workout or two, the reminder. "Fine" saves; another day, another tab or back leave the day as it was. The first routine goes on the day in sight. The tabs are in a capsule at the bottom. A routine that was not planned makes the day done.
- Storico is about one week at a time. The ring is filled with the workouts done out of those planned, with the week's time and volume over it and its workouts below. A finger on the bars, one for each of the last 16 weeks, chooses the week: they take the place of the squares. "Tutti gli allenamenti" has every workout saved, month by month, and no longer only the last 60. The running week is not compared with a whole one.
- The whole list of exercises can be opened from the tabs, with its search and its filters, to look at an exercise without making a routine.
- At the end of a workout the ring closes, with the time inside it, whether all of it was done or not. "Un altro giro" is always beside "Chiudi".
- The first launch is told by the ring: one question at a time, with gender, units, height, weight and year of birth chosen by turning it, with what to do over the ring and what is good to know under it. A white dot pulses at the top of each ring until it is touched, to show where to begin, and the words say to drag it. It stays where a day was chosen, for the next one. Gender and units show one answer at a time, the one under the finger, with a light that fades out behind it. Then the first routine: what it is and its name, written in the ring, then the days it is for, so that another day can have another one, and last the exercises that go in it. The days light up in the same way: two in a row join, and one taken off goes out slowly. Their letters are hidden until the finger passes, and a tap in the middle shows them all for a few seconds. The routine is then on its days in Settimana. The shade and the halo are gone. The alerts are offered last.
- The first launch starts with the gesture of the whole app: a dim ring that breathes and lights up under the finger. Once it has gone all the way round, from any point, either way and in more goes too, the questions begin. A white dot shows where to begin, and after a tap alone it shows the way. With a screen reader it is a button.
- The tutorial can be left only once the questions about the person are answered, while the first routine is being made. Before that Android's back goes back a question, and from the first screen it closes the app.
- Alerts and menus stand off the page: the rest of the screen goes dark, and they have a lighter ground with a thin edge.
- Settimana shows only what there is to do, the ring and "Cambia le routine di...". The person's name, if there is one, is at the top. The white dot pulses until the ring is touched for the first time. The days with something to do are lit on the ring, each fading into the next ones, with their letters. Once a workout is done, its minutes are in colour in the ring, without a tick that looks like a button. The routines have a tab of their own, "Routine", with the whole list of exercises beside them, under "Esercizi": those of today come first.
- Clearer words in the whole app, in the six languages: what a button does, what a pause stops, what each colour is for, with no technical words for files and notifications.
- In Settimana the day is over the ring in large letters, with a line that says to drag the dot below, and "Oggi" or the way back to it above. What there is to do is at the bottom of the screen, with "Inizia" near the thumb. On short phones the ring is a little higher. The letters of the other days show only as the finger passes, with a light that goes out behind it. A tap in the middle shows them all for a few seconds.
- A workout left behind is offered in a card under the ring, only when there is one: "Riprendi Core di giovedì?". It takes the place of the line over the ring. Once taken up, "Annulla" gives today its own workout back, or its rest.
- When the app opens, the ring of the icon grows and closes where Settimana has its own, then only the days with something to do stay lit: it is the same ring all the way.
- The site has the new look too, with new pictures in the six languages. In its demo the ring turns as in the app, with a finger, the mouse or the arrow keys. The dot stays under the finger, back for more time and on for less, and the two exercises move as smoothly as in the app.
- A new exercise: "Posizione del bambino a braccia avanti", held with the arms ahead. The other one brings them back along the body.
- Exercises done one side at a time, 211 of them, count "3 × 10 per lato": the workout says which leg, arm or side the set is on, mirrors the drawing, and goes to the other side at the tick, with the rest only after both. Timed ones change side by themselves, after a countdown as long as "Preparazione". The 76 that alternate, like lunges, count "in totale" and say how many for each side. Reps and weight are saved for each side, as one set. In Profilo, "Inizia da" chooses the first side and "Lati da allenare" one side only, for legs and arms; both can be changed for a single exercise, and "Fai un lato solo" in the workout's menu lasts only for that day. Saved routines stay as they are: the routine asks once for each exercise. The estimated length counts both sides.
- The exercise drawings move at the pace of the exercise: about two seconds each way for most of them, and as long for each side in the ones that alternate. Jumps, throws, Olympic lifts, carries and cardio stay quick. In the exercise details the movement between one pose and the next is filled in, so that slow does not mean jerky.
- A line under "Come si fa" says that drawings and texts are general guidance, and to check the exercises with a personal trainer. Profilo → Info has "Avvertenze", also on the site: when to ask a doctor, and what the author does not answer for.
- The "Tipo" filter has "Strongman": 21 exercises, which stay in "Forza" too. Own exercises can have it.
- The workout's ring says what to do, large and in colour, instead of "Lavoro" and "Ripetizioni": "Corri", "Spingi", "Tira", "Resisti", 16 verbs for the 949 exercises, in the six languages. Stretching says "Respira"; the person's own exercises say "Vai". Sets done one side at a time still say the side, like "Gamba destra". The site's demo does the same.
- An exercise's page says its type and its equipment, in the workout too. The 140 exercises whose equipment was unknown now have the real one, such as a pull-up bar, a sled or a kickboard, or "Corpo libero" when they need nothing. Bodyweight exercises that need a bar, a bench or a chair say so. The "Attrezzo" filter has eight more: bar, parallel bars, plates, box or step, suspension straps, stretching strap, sled and cones.
- During the workout, the calories stay open or closed as they were left, from one workout to the next, after closing the app too.
- In the first workout, a set with reps says what to do: "Fai 12 ripetizioni, poi tocca la spunta".
- In a set with reps the tick fades in from three to five seconds after the other buttons, at every set. New people took it for a button that starts the time. With a screen reader it is there at once.
- The "Muscolo" filter goes down to the single muscles: a tap on a group, like "Gambe", takes it whole as before and shows its muscles under it, each with a line that says where it is. Shoulders, chest and core are divided too. Groups and muscles go from the top of the body down. In Italian "Femorali" is now "Bicipiti femorali".
- The "Tipo" filter has "In coppia": the 18 exercises that need a second person. Own exercises can have it too.
- First launch: the first screen says that a short tutorial on the first steps is about to start. Android's back asks whether to leave it, from the first screen on: the page stays as it is, without shade and halo. The first questions are asked either way. The arrow at the top still goes back.
- The first questions no longer ask the name, which can be added in Profilo. The others are all needed again. Whoever had skipped them keeps using the app as before.
- Exercise details have a "Muscoli" section under "Come si fa": the body from the front and from behind, large, with the main muscles in full colour, the secondary ones dimmer, and their names. A tap on the small figure in the drawing goes there. Under the exercise name only the main muscles are left.
- First launch: each screen arrives in full light, so that everything on it is seen and can be used. The shade falls about a second later, with the halo, and waits for whoever is already touching, scrolling or typing.
- At the end of a workout, "Aggiornare la routine?" lists what was changed with − and +: weight, reps and time. The button beside each exercise saves its change at once, and another tap takes it back. Fewer reps or less time at the same weight are not listed. Without changes nothing is asked.
- At the end of a workout "Chiudi" is the full button, and one more round is outlined.
- During the workout, a button in the exercise's box opens a menu: "Aggiungi serie" adds one more set, like the last one. It can be saved in the routine too. The workout stands still while the menu is open.
- An exercise can be swapped for an alternative: up to six are proposed, that make the same movement for the same muscles, first with other equipment, and can be narrowed to one piece of equipment; or any other, through the search. Sets and rest stay, the weight is left empty. During the workout it is in the menu of the exercise's box and in the exercise details, and lasts only for that day: the routine's exercise can be taken back, and at the end the new one can be saved in the routine. While editing a routine it is in the exercise details and in its settings, and stays.
- A minimized workout can be ended from its bar: swiped aside, either way, it asks the usual question, to save it, go on or discard it. The workout stands still meanwhile.
- The bar of a minimized workout stands out from the rest: it is tinted with the colour of the moment, work or rest, the line of the progress is thicker, and the screen fades behind it.
- A weight changed in one round stays for the next ones, and for "Un altro giro".
- Fix: the warm-up sets of an extra round were counted as normal ones.
- A routine's page has its days: seven circles, and "Tutti i giorni". A day that already has a routine keeps it, and the new one goes after it. A change made for this week only stays.
- "Metti in pausa", in Profilo with the workout settings, stops the workouts from today, for as long as needed; "Togli la pausa", in Settimana, ends it. Both are held for three seconds: simple, but decided. With a screen reader, or for whoever cannot hold them, there is a question instead. No reminders meanwhile, paused workouts are not counted as missing, and the weeks in a row are suspended, not lost.
- After a pause, or some days without training, a line under "Inizia" offers to pick up from the first workout left behind, in place of today's. It is for today only.
- Storico shows the last week with a workout, instead of zeros after a week without any.
- Five exercises have a clearer name, in every language: the old ones spoke of a chair, or of two dumbbells where there is one.
- Exercise details tell how to do the exercise, in a few short steps, under your notes if there are any. All 949 are there in all six languages.
- Notes can be written, changed and taken away from the exercise details too, during a workout and while editing a routine. A note written during a workout stays in the routine.
- The first-launch guide finds today in the week on small screens at the weekend too.
- Choosing exercises, a line under the filters says how many there are, and how many the search and the filters leave.
- Credits: a line says that the exercise drawings are © Alberto Colella, all rights reserved. It shows only in builds that have them.
- While typing, a tap anywhere outside the field closes the keyboard, everywhere in the app. Switches and buttons still answer to that same tap. In the first questions the next one then lights up.
- First launch: everything but what to tap or fill in is in the shade, in the first questions and in the guide to the first workout. It can still be read and tapped. In the first questions the shade is lighter, and the answers given stay in the light.
- The app is free and complete: nothing is sold in it, and it does not connect to the internet. The privacy policy says so.
- In a set with reps, "Fatto" quickly fills the ring with green, then the workout moves on by itself. The ring is empty until then, as in a timed set. The button is a tick, round like pause and resume; screen readers still say "Fatto".
- In "I tuoi dati" a field can now be left empty. What is not given is never made up: without a weight there is no calorie estimate, and a tap on its place offers to add it.
- The workout's notifications have buttons: "Pausa" in a timed set, "Fatto" in a set with reps, "Pausa" and "Salta" in a rest, "Riprendi" while paused, "Inizia" at the end of the warm-up. They work with the screen off and after Android has closed the app, and timer, alerts and notification stay together. Opened again after that, the app goes back to the workout where it is.
- The reminder "È ora di allenarti" has "Inizia", which opens the app and starts the workout of the day.
- An alert goes away when the step it announced ends, and alerts call the exercises by their name in the app's language.
- Searching an exercise, an X on the right clears the text.
- The notification that stays during a workout has Stillset's lime too, like the others. On phones with the light theme Android turns it into a dark green, so it stays readable.
- Before Android 12, with the phone's light theme, the window behind the app is black instead of white, so it cannot flash while the app opens or the keyboard appears.
- Fix: exercises brought in by a restored copy or an import stayed separate from the same ones in the list, without a picture. They are now linked when their name matches, in any of the app's languages, on import, on restore and when the app opens. Sets, weights, notes, history and records stay. Your own exercises with a photo, or with different equipment, are left alone.
- Changing a routine, the rests, the countdown, the rounds and the warm-up switches are folded under "Tempi e opzioni", closed at first, with one line that says what they are set to. In each box an "i" explains what the value is. "Tempo di avvio" in Profilo has one too.
- In a routine and in the sets of an exercise, the first row slides a little to the left and shows the bin behind it, to tell that a swipe deletes it, during the first-launch guide too. Exercises stop once one has been deleted that way, sets once a set has.
- While typing the name of a new routine, the keyboard shows "next" instead of a tick: it leads to "Aggiungi esercizio". Searching an exercise, it shows the lens.
- The notifications, and on newer phones the permission for alerts on time, are offered right after the first screen, on one screen that says what they are for: one "Attiva" asks for both, "Salta" goes on. Whoever skipped it is asked the first time a reminder is set, and once on coming back to a workout left while a timer ran, which waits meanwhile. The first workout starts without interruptions. Later, Profilo → Allenamento says when alerts are off and opens the settings.
- The estimated calories use gender, age, height and weight, not only the weight (Mifflin-St Jeor equation). Without a year of birth they stay as before.
- The first questions ask the year of birth too, last, under a shorter text. Day and month can be added in "I tuoi dati", and are never made up. Dates already given stay whole. The question that lights up scrolls into view.
- Profilo: tapping your name opens "I tuoi dati", to change name, gender, birth and height, which could not be changed before.
- Exercise details show a moving line drawing of the exercise, for the body chosen in the profile. Exercises without a drawing keep the placeholder, and your own photo comes first. The drawings are not in this repository. The movement is smooth, slower at both ends, and takes the same time in every exercise.
- The drawing also moves in the small box of the workout. When choosing what to add to a routine every exercise has its picture: photo, still drawing, or its equipment in outline. Tapping it opens the exercise, with the moving drawing, the notes from your routines and a button to add it; the rest of the row adds it at once, as before. The exercises of a routine have the picture too, while editing it.
- The filters of the exercise list are three menus, with more than one choice each: type (strength, powerlifting, weightlifting, calisthenics, functional, cardio, plyometrics, stretching, yoga, Pilates, self-massage and "Tuoi"; an exercise can be of several), muscle and equipment. The neck is a muscle of its own there, no longer under the shoulders.
- Your own exercises can have one or more types too.
- 19 more exercises, most of them with body weight: archer pull-up and push-up, pistol squat, handstand, L-sit, V-sit, front lever, full planche, skin the cat, human flag, bear crawl, curtsy squat, Pendlay row, barbell thruster, two-hand kettlebell swing, single-leg dumbbell deadlift, lateral raises with a landmine and on the machine, ski ergometer. The holds start as timed sets.
- Profilo has a choice between a man and a woman for the exercise drawings. It starts from the gender given on first launch, which stays as it is.
- The two thigh machines are easier to tell apart: "Abduttori (apertura)" and "Adduttori (chiusura)", and the same in the other languages. Routines and history show the new names too.
- Fix: during the first-run guide the exercise pictures did not open the exercise, in the list and in the routine.
- Fix: "Plank laterale" starts as a timed set; "Piegamento e plank laterale", the hang cleans and snatches and what is done hanging from a bar start with reps.
- Fix: two exercises were called "Stretching" in Italian by mistake. They are now "Stacco a gambe tese e larghe con bilanciere" and "Leg curl da proni con resistenza del partner", in saved routines and history too.
- Cardio starts as timed: one set of 10 minutes for a run, a bike and the like, 3 sets of 30 seconds for burpees, sprints and the like. From 5 minutes up, + and − change a timed set by a minute.
- The − and + of a set's time and of the rests get bigger steps the longer it is: 5 minutes from 15 minutes up, 1 minute from 4, 30 seconds from 1, and less under a minute. In the workout they follow the time left (the rest's button too); in the settings, the time chosen. A set can now last up to 3 hours.
- Fix: with the phone's text at its largest the workout, its summary and the question before ending it did not fit the screen, and in other screens some words were cut or broken. The workout page now grows its text up to 120%, to leave room for the ring; everywhere else it follows the phone.
- 18 more exercises in the list, mostly with bands and body weight, such as Bird Dog, Pike Push-Up, Banded Row, Banded Lateral Walk, Doorway Chest Stretch and McGill Curl-Up.
- 15 more stretches for the back and the legs, such as Supine Spinal Twist, Downward Dog, Pigeon and Butterfly. A few stretches already there are now found by their common names too, such as Figure Four.
- First-run guide: only one thing is lime at a time. "Riposo" is no longer marked, what is already chosen turns white, and while a name is being typed nothing else lights up. The halo of "Fatto" is no longer cut by the edge of the screen.
- First questions: gender and units start with nothing chosen, height and weight wait for the units, and the text at the top is shorter.
- Fix: from 100 reps up, the number in the workout ring broke onto two lines. Long weights and times while editing a routine did the same with large system text.
- Your own exercises can have a photo, and can be changed or deleted: in the exercise list, swipe right to change and left to delete, or use the pencil beside the name in the routine. Deleting one leaves routines and history as they are. Photos go into exports.
- Equipment is a tag field, with the known equipment to tap and any other to type, and is shown in the app's language.
- Exercise list: rows are cards like in the routine, the chosen filter is lime, and "Tuoi" shows only your own exercises.
- The ring of "Pronto" is blue, like rest and the ring that opens a workout; lime is only for the exercise itself.
- At the end of the warm-up the session stops and asks whether to start the day's workout; "Not now" saves the warm-up alone and leaves the workout to do. A switch on the warm-up routine goes straight on instead, as before.
- The bars at the top, the exercise count and the name in the workout are those of the routine being done, not of the whole session.
- "Fatto" is lime like "Inizia": lime marks the button the workout waits for. Pause stays white.
- Paused, the ring, the label and the resume button are blue like the rest, not orange, and the ring breathes slowly instead of glowing (still when the phone's animations are off). The minimized bar follows.
- First-run guide: it now starts in Settimana. Today pulses, then "Nuova routine" in that day, so the first routine is already on a day when it is saved. Another day works too, and someone who leaves halfway finds today lit again.
- Spanish, Brazilian Portuguese, German and French: the whole app, the exercise names and the privacy policy. The app follows the phone's language, or the one chosen in Profilo.
- First questions: the same pulsing halo as the first-run guide lights up what to fill in next, from the name to "Inizia".
- Fix: in the first-run guide, tapping the routine's name closed the keyboard at once and took a second tap.
- The weekly recap lists every exercise that got better that week, by weight, reps or time, not only the heaviest one.
- Fix: warm-up sets no longer count in the week's volume.
- Fix: in the Storico calendar, workouts from before the clocks last changed were missing.
- Launch ring: sharper edge, with a fainter and wider glow like the workout ring's.
- No grey track under the lime ring: app icon, launch animation and the ring beside the name. Android's own launch screen is now plain black.
- Launch: only the icon's ring, which fills until it is the icon, then the app fades in. Android's own launch screen shows the same ring, empty.
- "Tempo di avvio" in Profilo → Allenamento sets how long a workout takes to start after "Inizia", from 0 to 10 seconds, for every routine. It is 5 seconds unless changed.
- The lead-in waits while the question about ending the workout is on screen.
- Starting a routine: the screen stays dark while a blue ring fills, the workout fades in, then the ring empties and the first set starts. It takes the place of the first "Pronto"; the ones between exercises stay as they were.
- The name "Stillset" now looks as on the site, "Still" white and "set" lime, with the icon's ring: on the first questions and at the bottom of Profilo.
- Fix: "Esercizio tolto · Annulla" in the routine editor no longer stays on screen forever; it goes away after a few seconds and when the editor closes.
- Minimize a workout: the arrow at the top shrinks it to a bar above the tabs, with the time, one button (pause, skip the rest, resume or Fatto) and a line that fills as the exercise goes on. Tap the bar to open it again.
- Calories moved from the top bar to a side panel beside the ring, opened with a tap on its tab. The set count is aligned right.
- Supersets: link an exercise to the next one; their sets alternate with no rest.
- Rounds: run a routine more than once ("Giri"), or add one more round from the summary.
- Set types: warm-up, to failure and drop set. Warm-ups count neither in records nor in sets; drop sets follow with no rest.
- Vibration goes through the app's own Android code with the media vibration setting, so silent mode and the alarm vibration setting don't mute it.
- Body weight: a card in Profile shows the current weight and updates it.
- First-run guide: after the first-launch questions a slowly pulsing halo lights up, one at a time, what to tap to make the first routine, put it on today and start it. Each halo stays until tapped; nothing is blocked.
- Profile warns when the phone's own vibration switch is off, with a button to its settings.
- Confetti on the summary of a finished workout, a bigger burst with a "New record" card.
- A build can plug in extra features (`ProFeatures`), with rows in Profilo → Dati.
- Moving to a new phone with Android's direct transfer (Android 12 and later) brings the data and the profile along. Android's cloud backup stays off.
- Profile and the monthly reminder say that Android's backup does not include Stillset.
- Privacy policy and first-launch texts say more exactly what the data is for.
- "Scrivimi" in Profile, in the official builds only: opens the mail app with version and phone already written.
- Softer sound when a timer ends: a chord that fades out, in tune with the countdown beeps.

## 0.9.0

First numbered version, before the Play Store release (planned as 1.0.0).

- Routines by weekday, exercise catalog in Italian and English, custom exercises.
- Workout player: ready countdown, timed and rep sets, rests, pause, time and
  weight controls, last time and personal best, estimated calories, screen lock.
- Alerts when a timed step ends while the app is in the background.
- History with heatmap and weekly recap.
- Import from GymMane, Strong, Hevy, FitNotes and CSV; JSON export and restore.
- Health Connect.

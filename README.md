# Rebellion • Solara Coast 0.1

An original third-person rescue and driving prototype in Godot 4.4.1. Explore a procedurally built coastal district with traffic, pedestrians, a garage, day and night, and rain. Early alpha with stylized primitive models, synthesized sound, and arcade handling. Developed with AI assistance.

## Run from source
Install [Godot 4.4.1](https://godotengine.org/download/archive/4.4.1-stable/), download and extract this repository, import project.godot and press F5. Or run `godot --path .` in the repository folder. No plugins or downloaded assets required.

## Last Light
Press F near the red sedan. Follow the northbound boulevard for 315 m in the outer lane. Hold Space about 40 m before the yellow marker at top speed. Stop within 10 m, press E, then turn left with W + A from a standstill when traffic clears. Return south. Stop near the original parking spot and press E for $350. Free drive continues. N replays the job.

## Keys
Mouse looks around. WASD walks or drives. Shift runs. Space jumps on foot or brakes in a car. F enters or exits while stationary. R toggles rain. T skips four hours. Esc pauses. Q in pause quits. F3 toggles performance. F11 toggles fullscreen. M mutes. C recovers the car and player to spawn. F5 saves. F9 restores. Completion autosaves to the same slot. One previous backup is kept. Loading is manual. Saves live under %APPDATA%/Godot/app_userdata/Rebellion - Solara Coast.

## Testing
Run godot --headless -s test.gd --quit-after 60 and repeat with turn.gd. Look for PASS and no errors. Test saves use a separate name.

## Limitations
Early prototype. Playable land is approximately 370 by 500 m with a scenic sea edge. Road traffic follows fixed lanes and loops at the boundary. Pedestrians lack collision and may clip scenery. Car has arcade movement, no suspension, animated doors or visible passenger. Recovery resets position even during a job. Streetlights are emissive decor. Some camera clipping is possible. Save data is only partially validated.

## Roadmap
1. Finish district interactions, traffic turns, vehicle audio, character rigs and garage detailing.
2. Prototype independent suspension and tyre grip against existing controlled drive tests.
3. Add NPC schedules, emergency response and economy.
4. Stream countryside and wildlife.
5. Introduce Maya and branching rescue cases.
6. Expand the coast and travel options.
7. Profile on target Windows hardware and produce a release export.

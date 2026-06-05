# IndieGuide — Expert System Knowledge Pack

> Full extraction from the Canva deck (`Game_development.pdf`) and the interview/report doc (`Question_to_ask_Dr_Mas_Idayu.docx`), organised for building the Flutter expert-system app.
>
> **Stack to build against (from the deck, the authoritative version):** Flutter (Dart) UI, JSON knowledge base, custom Dart rule matcher with forward + backward chaining, no LLM. Section 6 of the Word doc mentions Gemini/Python, but that contradicts the deck's "no black-box LLM" framework — ignore it for the rule-based build.

---

## 1. Project Metadata

| Field | Value |
| --- | --- |
| System name | IndieGuide — The Indie Game Dev Expert System |
| Course | WID2001 Knowledge Representation and Reasoning |
| Semester | Semester 2, Session 2025/2026 |
| Topic | Indie Game Developer Advisor for Beginners |
| Group | OCC 1 Group 20 — "Learn and Hustle" |
| Lecturer | Dr. Shapla Khanam |
| Domain Expert | Madam Mas Idayu Md Sabri |
| SDG alignment | SDG 4 — Quality Education (Target 4.4) |
| Interview video | https://drive.google.com/file/d/1xvy7KRS3lxheZLBbXYMUwilR9Iqts_A/view |
| Canva design | https://www.canva.com/design/DAHJ_aZSOdY/v1uLqQpvqcxUPDOa9Vl68A/edit |

### Team & Roles

| Name | Matrix | Role |
| --- | --- | --- |
| Kearney Leith Julius | 23001894 | Project Manager |
| Adam bin Azuddin | 23002641 | Programmer |
| Ameer Zafran bin Mohd Abdullah Shabri | 23002223 | Domain Expert |
| Nabil Irfan bin Muhamad Sakowi | 23001886 | Knowledge Engineer |
| Raja Iqbal Alauddin Bin Raja Khalid | 23002299 | End User |

**Role responsibilities (from the planner slide):**
- **Project Manager (PM):** Coordinates milestones, manages risk timelines, audits the full dev process.
- **Knowledge Engineer (KE):** Formulates elicitation parameters, leads the structured scenario-based interviews with the expert.
- **Programmer (Pr):** Builds the Flutter mobile layout, structures the JSON files, builds the forward-chaining inference algorithm.
- **Domain Expert (DE) / End User (EU) liaison:** Ensures design integrity matches expert rule requirements, cross-checks usability against beginner profiles.

---

## 2. Introduction & Problem

The game dev industry has grown fast over the past decade, largely from the rise of indie development. Accessible engines like Unity and Godot lowered the barrier to entry so individuals and small teams can ship games without a big studio's resources.

The catch: beginners often lack the structured guidance to make good technical and design decisions early. Common beginner pitfalls:
- Choosing an engine that doesn't match their skill level or project scope.
- Setting unrealistic goals.
- Neglecting performance constraints for the target platform.
- Failing to modularise the development process.

These pitfalls are well documented and largely **rule-based**, which makes them a strong fit for an expert system. A developer's situation (skill level, target platform, team size, genre) maps predictably to a set of recommended actions — the same property that made expert systems work in medicine, law, and engineering.

**The solution — IndieGuide:** a rule-based expert system that assists beginner and intermediate indie developers across key dev stages. Three core components: a Knowledge Base (encoded expert rules), an Inference Engine (applies rules to user input), and a User Interface (collects input, returns actionable guidance).

---

## 3. Objectives

1. Elicit and encode game dev knowledge from a domain expert into a structured rule-based knowledge base capturing decision logic for beginner/intermediate indie developers.
2. Design and develop a functional ES prototype (KB + IE + UI) that provides context-aware guidance.
3. Assist novice developers in selecting an appropriate engine and dev approach based on experience level, target platform, team size, and project scope.
4. Guide developers in identifying and resolving common performance issues through a structured troubleshooting module.
5. Support SDG 4 by democratising access to expert game dev knowledge, especially for self-taught developers with no professional mentorship.
6. Validate the ES through testing with the domain expert and end users; evaluate accuracy, usability, and practical relevance.

---

## 4. Literature Review — Related Expert Systems

Reference systems studied (useful as design precedent for the inference and rule-encoding approach).

### CLIPS (C Language Integrated Production System)
Classic production-rule ES shell — listed as the foundational rule-based reference.

### Pitako
- Suggests objects, interaction rules, and map placements.
- Defines rules for what happens when two objects collide.
- Tells the designer exactly where to place objects; uses smart placement logic (e.g. avoids spawning enemies right next to the player at the start, to prevent instant deaths).
- Uses **Video Game Description Language (VGDL)**: turns a game into a predictable list of visual objects (sprites) and collision rules, so the AI can catalog and compare building blocks across games.
- Uses the **Apriori algorithm** to learn pattern relationships (e.g. "shooter character" implies "missile object") and auto-recommend items to the designer.

### Sentient Sketchbook
- Computer-aided design tool for building game levels via low-resolution map sketches on a grid of tiles.
- Acts as a "colleague," giving real-time feedback and suggesting ideas as the user edits.
- Auto-checks map **feasibility**: a map is playable only if every base and resource is reachable; checks that resources, safe areas, and exploration difficulty are balanced across players.
- Offers "displays" to reveal hidden properties: choke points, dead ends, shortest paths between bases.
- Runs **six genetic algorithms** in the background to optimise the map against gameplay metrics; a **seventh "novelty search"** algorithm creates unexpected, divergent maps rather than high-scoring ones.
- Converts the blocky grid sketch into a detailed, organic-looking map (organic synthesis from cellular-automata-based sketches).

### Tanagra
- Mixed-initiative level-design assistant for **2D platformers**, combining human input with automated generation.
- Uses **A Behavior Language (ABL)** to manage hierarchical level-geometry patterns; monitors designer changes in real time and regenerates portions as needed.
- Uses the open-source **Choco** constraint library to enforce geometric relationships, guaranteeing platforms/gaps always satisfy playability (zero blind jumps or impossible gaps).
- **Working memory** is the central hub where ABL, Choco, and the UI exchange geometry/action/constraint info.
- Levels are organised around **"beats"** (frequency of player actions like jumping/attacking), which map to player movement models (running speed, jump height). Beats glue patterns together and set their length.
- Single-beat patterns: simple platforms, gaps, enemies, "stompers," springs. Multi-beat patterns (staircases, pits) combine single beats with extra constraints.
- Avoids slow evolutionary methods so feedback is immediate while keeping levels playable.

### Ludi
- Automated platform to define, evaluate, and generate **combinatorial board games** using evolutionary algorithms.
- Uses a high-level **Game Description Language (GDL)** built from **"ludemes"** — basic units of game info, similar to data types in programming. Rules can be represented as a task-tree-like structure.
- **Core framework modules:** Strategy Module (how games are played), General Game Player / GGP (plays any defined game without game-specific code), Synthesis Module (generates game rules), Criticism Module (evaluates game quality).
- Measures quality through **self-play simulation** (thousands of automated matches) against four metrics:

| Metric | Meaning | Weight (Ludi critique pie chart) |
| --- | --- | --- |
| Depth | Tactical complexity / choice richness | 35% |
| Drama | Tension and comeback possibilities | 30% |
| Decisiveness | Eliminates draw loops; clear winner | 20% |
| Clarity | Simplicity of rule comprehension | 15% |

- **Evolutionary operations:** Selection (keep highest-quality rules), Crossover (combine rule sets), Mutation (random rule changes for novelty).

---

## 5. Specific Domain — Unique Use Case

**Domain:** expert system for indie game development decision support (beginner-focused).

**Why it's unique:** existing tools (Unity docs, YouTube, Reddit, general AI assistants) require you to *already know the right question to ask*, or give fragmented/conflicting answers, or don't encode domain-specific heuristics in a structured, explainable, rule-based inference system. IndieGuide consolidates a practising game-dev educator's heuristics into formal IF-THEN rules with a defined inference engine and traceable reasoning. It functions as a **virtual game mentor**.

### Four core decision areas (deck version)
1. **Platform & Scope** — recommend mobile / PC / both based on team size, skill level, budget constraints.
2. **Engine & Toolchain** — recommend Unity / Unreal / Godot based on project type, experience, target platform.
3. **Performance Optimisation** — diagnose GPU vs CPU bottleneck; recommend settings for low-end devices.
4. **Game Mechanics & Logic** — advise on NPC behaviour trees, dialogue logic gates, combat progression conditions.

### Five decision areas with concrete IF-THEN rules (report version — the build spec)

**Decision Area 1 — Platform & Scope Selection**
*Expert source: "to decide what game to make we must know our skill and knowledge level, time and the budget, and what kind of game you want to make."*
- IF beginner AND solo team AND limited budget → recommend 2D mobile game in Unity, scope limited to a single core mechanic before expanding.
- IF moderate experience AND small team (2–5) AND PC target → recommend Unity (2D / lightweight 3D) or Godot (pure 2D); advise against Unreal until team competency increases.
- IF high-fidelity 3D AND mid-size team AND sufficient budget → recommend Unreal Engine (note steeper learning curve and higher hardware requirements).

**Decision Area 2 — Performance Optimisation**
*Expert source: "turn the settings to low graphic… higher graphics need to render more frames and overload the CPU… GPU checks graphics; CPU needs to optimise part of the game/mechanics/memory dump."*
- IF target is low-end mobile → reduce polygon count, disable post-processing, cap frame rate, lower texture resolution.
- IF game loop lagging AND GPU usage high → bottleneck is rendering: reduce draw calls, use sprite atlases, lower shader complexity.
- IF game loop lagging AND CPU usage high → bottleneck is logic/memory: optimise NPC update loops, reduce per-frame physics, use object pooling.

**Decision Area 3 — Game Mechanics & NPC Logic**
*Expert source: "NPC behaviour is really rule-dependent because it doesn't roam freely and only needs to do its function… now there is NPC who can do things freely which is AI-based."*
- IF game needs NPCs AND team is beginner → use rule-based behaviour trees (patrol → detect → chase → attack) rather than AI-based free behaviour.
- IF dialogue contains mission-critical info → don't put puzzle hints / essential clues in skippable dialogue; use environmental cues or persistent UI instead.
- IF game is sandbox-type with no defined end goal → NPC rule constraints are lower priority; focus on player-driven interaction systems.

**Decision Area 4 — Engine & Toolchain Selection**
*Expert source: "Industry usually uses Unreal. Students usually use Unity. Unreal has a better graphics engine but is heavier. Unity is more flexible for mobile. Most engines use C#."*
- IF student / first-time dev AND mobile target → recommend Unity + C# (cross-platform, beginner-friendly IDE, largest indie community).
- IF photorealistic graphics AND PC/console AND prior C++ experience → recommend Unreal Engine.
- IF purely 2D AND wants open-source / no licensing cost → recommend Godot + GDScript.

**Decision Area 5 — Development Methodology & Scoping**
*Expert source: "there is a lot to plan for each thing — character, environment, graphics — because each is its own module. Start out small."*
- IF no MVP defined before production → halt; require scope definition; break project into independent modules (character movement → interaction → environment → UI) before writing production code.
- IF proposed feature list exceeds what's achievable in the stated time/team size → flag scope risk; recommend cutting to the single core mechanic first.

### SDG 4 alignment
Aligns with **SDG 4 (Quality Education), Target 4.4** — substantially increase youth/adults with relevant technical and vocational skills. IndieGuide democratises practitioner-level guidance as a "digital vocational mentor," relevant in contexts (incl. Malaysia) where formal game-dev training infrastructure is limited relative to industry growth.

---

## 6. Subject Matter Expert

**Madam Mas Idayu Md Sabri (DS45)** — Game Development Lecturer, Year 3 Multimedia, Universiti Malaya.

- **MSc Computer Science**, University of Bath, UK (2003)
- **BSc (Hons) Computer Science**, Universiti Malaya (2001)
- **Research specialisations:** Edutainment, Serious Games, Gamification, Audio Synthesis.

**Why selected (per Cooke 1994 criteria):** teaches the exact target demographic (Year 3 student developers); Serious Games specialisation gives pedagogically calibrated knowledge; hands-on with production pipelines, Unity, and Unreal; balanced academic + practitioner perspective.

**Knowledge elicitation method:** Structured Scenario-Based Interview.
- *Scenario-based probing* — e.g. "If a game targets low-end mobile, what settings do you turn off first?" → extracts concrete IF-THEN production rules.
- *Heuristic probing* — e.g. mental checklist for diagnosing a lagging game loop → surfaces tacit reasoning not in textbooks.

**Session scope:** 5 of 8 question sets answered. 3 intentionally classified out-of-scope for beginner focus: good vs bad architecture (too abstract), CI/CD deployment tools (DevOps irrelevant for solo beginners), procedural generation tools (advanced, contradicts "start small").

---

## 7. Knowledge Elicitation — Full Interview Transcript

The raw expert answers. These are the source of every rule — keep them attached to rule justifications in the app.

### Discovery Phase
**Q: First three technical constraints you check on a new project?**
> To decide what game to make we must know our skill and knowledge level, time and budget, and the kind of game you want to make.

**Q: A task in game dev that is very rule-dependent (UI layout, NPC behaviour, asset optimisation)?**
> Games are really rule-dependent. A sandbox game is less rule-dependent because it has no final goal. NPC behaviour is really rule-dependent because it doesn't roam freely and only does its function. But now there are AI-based NPCs that can do things freely. Games are now more layered with more side missions, and to a certain extent they are rule-based.

**Q: Aligning technical choices with sustainability (SDG 12 / lower energy use)?**
> *(not answered)*

### Knowledge Elicitation — Logic & Heuristics
**Q: For a low-end mobile device, what do you turn off immediately?**
> Turn settings to low graphics. Why graphics and not other things? Higher graphics need to render more frames and overload the CPU. 12 fps minimum. Does frame rate depend on frame size? No.

**Q: Rules of thumb for balancing high-fidelity graphics with frame-rate stability?**
> *(not answered)*

**Q: When a game loop lags, your mental checklist for finding the bottleneck (GPU/CPU/memory)?**
> GPU: check the graphics. CPU: optimise a certain part of the game / mechanics / memory dump.

**Q: For a simple dialogue or combat system, what logic gates determine player progression?**
> Dialogue: better to have a skip button. Better if the dialogue doesn't highly correlate with the game mission — e.g. the dialogue better not contain the puzzle hint, because the player might skip it.

**Q: High-latency sync — Client-Side Prediction vs Deterministic Lockstep?**
> *(not answered)*

**Q: Memory spikes during level transitions — asset loading / garbage collection changes?**
> *(not answered)*

**Q: Audio elements per genre and what influences the choice?**
> *(not answered)*

**Q: A time the "technically correct" audio didn't feel right, and how you changed it?**
> *(not answered)*

**Q: For a beginner focused on visuals, are shaders essential or optional?**
> *(not answered)*

**Q: For a visuals-focused beginner — pixel art, low-poly 3D, or hand-drawn 2D, and what software?**
> *(not answered)*

**Q: Ideal starting resolution for 2D character sprites (16/32/64/128 px)?**
> *(not answered)*

**Q: Character design — use references or design from imagination?**
> *(not answered)*

### Industry Standards & Tools
**Q: Industry-standard frameworks/plugins in Godot, Unity, Unreal?**
> Industry usually uses Unreal. Students usually use Unity. Unreal has a better graphics engine but is heavier. Unity is more flexible for mobile apps and gives beginners more control over the game. Language: most engines use C#. Java is also good. Python has plugins that make it simple.

**Q: Official docs / white papers you refer to when stuck on architecture?**
> *(not answered)*

**Q: What makes a "good" vs "bad" software architecture in a 2D/3D game?**
> *(not answered — classified out-of-scope)*

**Q: CI/CD tools for multi-platform deployment of large game binaries?**
> *(not answered — classified out-of-scope)*

**Q: For zero art skills — free asset packs (Kenney, OpenGameArt) or paid stores?**
> *(not answered)*

**Q: For a massive open world — procedural generation tools (Houdini Engine, Gaea)?**
> *(not answered — classified out-of-scope)*

### Validation & Final Advice
**Q: If a student followed a cheatsheet from your advice, what mistake would they still make?**
> Students are too ambitious and don't plan out properly before they start. There's a lot to plan for each thing — character, environment, graphics — because each is its own module. Start out small: character movement first, then movement interaction, for example.

**Q: First thing you ask a developer who comes for advice (experience, team size, or something else)?**
> Developers nowadays put in too many things and the player can't focus on the game. Sometimes seasonal/extra missions side-track the player. Find a company that has stood for a long time and stayed relevant. A game should cater to different generations.

**Q: Specific SMEs or companies whose work we should look into?**
> *(not answered)*

---

## 8. ES Software & Tools (build target)

| Component | Tool | Purpose |
| --- | --- | --- |
| Front-end / UI | **Flutter (Dart)** | Responsive mobile interface; captures user constraints (budget, team composition, performance lag) via clean form-based dropdowns. |
| Knowledge Base | **Structured JSON** | Dedicated, isolated store for the rule sets elicited from the expert; verifiable and scalable. |
| Inference Engine | **Custom Dart rule matcher** | Forward- + backward-chaining; evaluates active user facts against JSON rules to produce deterministic, repeatable recommendations. |

> Note: the deck explicitly avoids probabilistic "black-box" LLMs to meet academic requirements. The IE is deterministic IF-THEN matching only.

Game-dev tools the KB *advises about* (not the build stack): Unity (student-friendly, flexible for mobile), Unreal (better graphics, heavier), Godot (open-source 2D). Languages it references: C# (most engines), Java, Python.

---

## 9. ES Framework — The 3 Components

The system is a traditional rule-based AI system. It matches user inputs directly against the structured KB using explicit IF-THEN production rules.

1. **Knowledge Base (KB)** — Declarative knowledge representation. Stores human expertise as explicit, independent IF-THEN conditional statements. Maps the expert's diagnostic insights and benchmarks directly into logical operational rules.
2. **Inference Engine (IE)** — Forward-chaining (data-driven) reasoning for the main flow: starts from user-provided facts and applies inference rules to reach a conclusion. Evaluates inputs (solo status, budget constraints, lagging loops) against the rule base to fire the correct remedy. (Backward chaining is used for troubleshooting/feasibility.)
3. **Separated core architecture** — Decoupled model: strictly isolates factual data storage (KB) from processing/control logic (IE), so the team can update or scale the system's knowledge without modifying the application codebase.

---

## 10. ES Architecture — KB & IE Structure (the core build spec)

### 10.1 How the pieces fit together
Classic rule-based layout: **Knowledge Base + Fact Base → Inference Engine → Explanation Facility → User Interface**. A separate **Knowledge Acquisition** path turns the domain expert's knowledge into rules loaded into the KB.

**Flow:** developer answers questions in the UI → answers become facts in the Fact Base → IE compares facts against IF-THEN rules in the KB → fires matching rules → produces recommendations → Explanation Facility attaches a plain-language reason → UI shows a colour-coded report.

### 10.2 Knowledge Base structure — two halves

**Rule Base** — long-term, fixed knowledge. Expert advice as IF (condition) THEN (action) production rules. *Analogy: a recipe book of "if this, then do that."*

**Fact Base (Working Memory)** — short-term, changing knowledge. Facts about the developer's current project, gathered during the session (e.g. `experience = beginner`, `platform = low-end mobile`). *Analogy: a sticky note of what we know about you right now.* The IE reads it, fires matching rules, and writes new facts back to it.

### 10.3 Anatomy of a production rule

| Field | Stores | Example |
| --- | --- | --- |
| Rule ID | Unique label for tracing/debugging | `R-ENG-01` |
| IF (conditions) | Facts that must all be true to fire | `experience = beginner AND team = solo AND budget = limited` |
| THEN (action) | Recommendation or new fact produced | `recommend engine = Unity (2D, mobile) using C#` |
| Priority | Order when several rules match | Medium |
| Justification | Plain-language "why" shown to the user | Beginner-friendly, flexible for mobile, large learning community |

Sample rule written out:
```
R-ENG-01:
  IF experience = beginner
     AND team = solo
     AND budget = limited
  THEN recommend engine = Unity (2D, mobile), language = C#
  WHY: beginner-friendly, flexible for mobile, big learning community.
```

### 10.4 Rule modules
Rules are grouped into modules mirroring the expert's decision areas. Each rule lives in exactly one module.

| Rule module | Decision it supports | Representative rule |
| --- | --- | --- |
| Engine & Setup Selection | Engine, dimension, language for the team | IF experience = beginner AND platform = mobile THEN recommend Unity (2D) with C# |
| Performance & Troubleshooting | Diagnose/fix lag, frame-rate, memory | IF platform = low-end mobile THEN graphics quality = low AND target frame rate >= 12 FPS |
| Scope & Project Planning | Stop over-ambition before coding | IF MVP not defined THEN halt and define scope; build one module at a time (movement before interaction) |
| Game Mechanics & Narrative | Dialogue, combat, NPC logic | IF dialogue carries mission-critical info THEN decouple it from skippable dialogue |
| Asset & Visual Guidance | Art direction for low art skills | IF team has zero art skills THEN start from reference and a small, consistent art style |

### 10.5 Fact slots (Fact Base schema)

| Fact slot | Typical values | Source |
| --- | --- | --- |
| `experience` | beginner / intermediate | wizard |
| `team_size` | solo / small team | wizard |
| `budget` | limited / moderate | wizard |
| `target_platform` | low-end mobile / PC / console | wizard |
| `genre` / `scope` | 2D platformer, sandbox, etc. | wizard |
| `symptom` | frame loop lagging, memory spike on level load | troubleshooting |
| *derived* | `recommended_engine`, `graphics_quality`, `scope_warning` | written by the engine after rules fire |

### 10.6 Inference Engine — Match → Resolve → Fire
The engine repeats one loop until no new rules can fire:
1. **Match** — compare every rule's IF part against current facts; satisfied rules go into a shortlist (conflict set).
2. **Resolve** — if more than one matches, pick which fires first by priority (see 10.8).
3. **Fire** — run the chosen rule's THEN; usually adds a new fact, which may satisfy other rules' IF parts.

Firing rules link into an **inference chain** — the traceable trail of how advice was reached.

### 10.7 Two reasoning directions
- **Forward chaining (data-driven)** — main recommendation flow / advisory wizard. Start from the developer's facts, fire every matching rule to build recommendations. *ELI5: "Here's what I have — what can I make with it?"*
- **Backward chaining (goal-driven)** — feasibility check + troubleshooting. Start from a goal ("why is my game lagging?"), search for rules whose THEN could produce it, then try to prove their IF parts (asking for missing facts). *ELI5: "I want this dish — do I have the ingredients?"*

**Why both:** recommendations are naturally forward (facts first); diagnosis is naturally backward (goal first). Same KB powers both without rewriting rules.

### 10.8 Conflict resolution (priority order)
When several rules match, fire in this order:

| Priority | Category fired first | Reason |
| --- | --- | --- |
| 1 (highest) | Scope & planning ("halt" rules) | Scope creep is the top cause of indie failure — resolve first |
| 2 | Engine & setup selection | Foundational choice the rest depends on |
| 3 | Performance & troubleshooting | Relevant once a project/engine exists |
| 4 (lowest) | Mechanics, narrative & assets | Final refinements |

### 10.9 Worked example — full inference chain
User: beginner, solo, limited budget, low-end mobile, no MVP defined.

**Facts:**
```
experience = beginner    team = solo    budget = limited
target_platform = low-end mobile    mvp_defined = no
```
**Rules:**
```
R-SCO-01:  IF mvp_defined = no THEN warn "define MVP first" (RED zone)   [priority 1]
R-ENG-01:  IF experience = beginner AND team = solo AND budget = limited
           THEN recommend engine = Unity (2D, mobile), language = C#     [priority 2]
R-PERF-02: IF target_platform = low-end mobile
           THEN graphics_quality = low AND target_fps >= 12              [priority 3]
```
**Trace:**
1. Match: R-SCO-01, R-ENG-01, R-PERF-02 all satisfied.
2. Resolve: R-SCO-01 (scope) fires first by priority.
3. Fire R-SCO-01 → `scope_warning = on`, flags RED zone.
4. Fire R-ENG-01 → `recommended_engine = Unity (2D mobile)`.
5. Fire R-PERF-02 → `graphics_quality = low`, `target_fps >= 12`.
6. No further matches → stop; UI shows combined triage report.

**Result:** RED warning to define scope before coding; recommend Unity 2D mobile + C#; low graphics, min 12 FPS — each line shown with its justification.

### 10.10 Supporting components
- **Explanation Facility** — answers "how did you reach this?" (replays the inference chain) and "why do you need this fact?" (names the requesting rule). Turns the colour-coded report into a teaching tool (supports SDG 4).
- **Knowledge Acquisition** — three stages: elicitation (structured interview) → intermediate representation (readable IF-THEN statements) → executable form (JSON production rules the IE runs).

### 10.11 UI behaviour (from the deck)
- **Input:** multi-step wizard — define project goals, budget, platform constraints, feature lists (form-based dropdowns).
- **Output:** triage-style report with **traffic-light severity** (Red / Yellow / Green) indicating the risk level of each design choice.

---

## 11. Starter JSON schema for the Flutter app

A drop-in shape for the JSON knowledge base, matching the rule anatomy above.

```json
{
  "facts_schema": {
    "experience": ["beginner", "intermediate"],
    "team_size": ["solo", "small_team"],
    "budget": ["limited", "moderate", "sufficient"],
    "target_platform": ["low_end_mobile", "pc", "console"],
    "genre": ["2d_platformer", "sandbox", "rpg", "shooter", "other"],
    "mvp_defined": ["yes", "no"],
    "symptom": ["frame_loop_lagging", "memory_spike_on_level_load", "none"],
    "resource_usage": ["gpu_high", "cpu_high", "unknown"]
  },
  "rules": [
    {
      "id": "R-SCO-01",
      "module": "scope_planning",
      "priority": 1,
      "if": { "mvp_defined": "no" },
      "then": { "scope_warning": "on", "zone": "red" },
      "why": "Scope creep is the top cause of beginner failure. Define an MVP and build one module at a time (movement before interaction) before writing production code."
    },
    {
      "id": "R-ENG-01",
      "module": "engine_setup",
      "priority": 2,
      "if": { "experience": "beginner", "team_size": "solo", "budget": "limited" },
      "then": { "recommended_engine": "unity_2d_mobile", "language": "csharp" },
      "why": "Beginner-friendly, flexible for mobile, largest indie community."
    },
    {
      "id": "R-ENG-02",
      "module": "engine_setup",
      "priority": 2,
      "if": { "genre": "2d_platformer", "budget": "limited" },
      "then": { "recommended_engine": "godot", "language": "gdscript" },
      "why": "Open-source, no licensing cost, strong for pure 2D."
    },
    {
      "id": "R-ENG-03",
      "module": "engine_setup",
      "priority": 2,
      "if": { "target_platform": "pc", "experience": "intermediate" },
      "then": { "recommended_engine": "unreal", "language": "cpp" },
      "why": "Better graphics engine for high fidelity, but heavier and steeper learning curve."
    },
    {
      "id": "R-PERF-01",
      "module": "performance_troubleshooting",
      "priority": 3,
      "if": { "target_platform": "low_end_mobile" },
      "then": { "graphics_quality": "low", "target_fps": ">=12" },
      "why": "Higher graphics force more frames and overload the CPU. 12 FPS minimum on low-end devices."
    },
    {
      "id": "R-PERF-02",
      "module": "performance_troubleshooting",
      "priority": 3,
      "if": { "symptom": "frame_loop_lagging", "resource_usage": "gpu_high" },
      "then": { "fix": "reduce_draw_calls_sprite_atlas_lower_shaders", "zone": "yellow" },
      "why": "High GPU usage points to a rendering bottleneck."
    },
    {
      "id": "R-PERF-03",
      "module": "performance_troubleshooting",
      "priority": 3,
      "if": { "symptom": "frame_loop_lagging", "resource_usage": "cpu_high" },
      "then": { "fix": "optimise_npc_loops_object_pooling_reduce_physics", "zone": "yellow" },
      "why": "High CPU usage points to a logic/memory bottleneck."
    },
    {
      "id": "R-MECH-01",
      "module": "mechanics_narrative",
      "priority": 4,
      "if": { "genre": "rpg" },
      "then": { "npc_logic": "rule_based_behaviour_tree", "dialogue": "add_skip_button_decouple_hints" },
      "why": "Rule-based behaviour trees suit beginners; don't hide mission-critical hints in skippable dialogue."
    }
  ]
}
```

> The `target_fps` and `fix` values are strings for clarity; in Dart, model the conditions/actions as `Map<String, dynamic>` and match each key/value against the Fact Base.

---

## 12. Project Planner

### Timeline
| Date / Week | Milestone |
| --- | --- |
| 13 Apr 2026 (Week 6) | Release of group project brief |
| Weeks 6–8 | Initial planning; identify and schedule the Domain Expert |
| 12 May 2026 (Week 9) | Interview with Domain Expert; video proposal slide report due (Task 1, 5%) |
| Weeks 9–11 | Knowledge parsing & rule extraction |
| Weeks 12–13 | System development & testing; final deliverables and wrap-up |

### Gantt chart (work packages)
| Work package | Roles | Weeks |
| --- | --- | --- |
| Initial Planning & Expert Selection (brief release, domain exploration, scheduling the DE) | PM & all members | 6–8 |
| Knowledge Elicitation & Presentation Submission (structured interview 12 May) | KE & all members | 9 |
| Knowledge Parsing & Rule Extraction (transcribe, isolate heuristics, translate to IF-THEN, script into JSON KB) | KE & Programmer | 9–11 |
| System Development & Verification (build Dart forward-chaining logic, integrate Flutter input forms, validate edge cases) | Programmer & PM | 12–13 |
| Final Deliverables & Project Wrap-up | All members | 13 |

### Report section ownership
1. Introduction — Ameer
2. Objective — Ameer
3. Literature Review — Adam Azuddin
4. Specific Domain — Nabil
5. Subject Matter Expert — Nabil
6. ES Software & Tools — Keni
7. ES Framework — Keni
8. ES Architecture (KB & IE) — Raja
9. ES Project Planner (Gantt & roles) — Raja
10. References — Ameer and Adam

---

## 13. References

- Harrington, J. L. (2002). *Relational database design clearly explained.* Morgan Kaufmann.
- Jackson, P. (1998). *Introduction to expert systems* (3rd ed.). Addison-Wesley.
- Millington, I., & Funge, J. (2009). *Artificial intelligence for games* (2nd ed.). Morgan Kaufmann.
- Unity Technologies. (2024). *Unity documentation: Performance optimization for mobile.*
- Epic Games. (2024). *Unreal Engine documentation: Optimization and performance.*
- Godot Engine Contributors. (2024). *Godot documentation.* https://docs.godotengine.org
- United Nations. (2015). *Transforming our world: The 2030 agenda for sustainable development.*
- Rogers, S. (2014). *Level up! The guide to great video game design* (2nd ed.). Wiley.

*Additional Section-4 web references (Chandler & Powell 2026; Gitnux 2025; Accio Research 2025; Slater 2023; UN 2025; UNESCO 2025) exist in the draft but are not in the final deck reference list.*

---

## 14. Images & Diagrams in the Deck

Described here since the visuals carry build-relevant info. (Raw image bytes aren't embedded in markdown — say the word if you want them exported as PNGs.)

| Slide | Image | What it shows / build relevance |
| --- | --- | --- |
| 1 | Title screen | Retro pixel/arcade theme (black bg, neon pink + green), START / MENU / SIGN IN buttons. Sets the app's visual style direction. |
| 2 | Team table | The 5-member roster (see Section 1). |
| 7 | Pitako concept cards | VGDL, Apriori algorithm, smart placement logic — text captured in Section 4. |
| 9 | Sentient Sketchbook "MiniDungeon Level Sketching" screenshot | UI with tile grid, viewing modes (Monster Killer / Treasure Collector / Baseline), success bars, speech-bubble suggestions. Example of a mixed-initiative design tool UI. |
| 10–11 | Tanagra platformer screenshots | 2D platformer level + beat-pacing timeline editor (drawing canvas, control panel, beat timeline). |
| 13 | Ludi critique **pie chart** | Depth 35%, Drama 30%, Decisiveness 20%, Clarity 15% (data in Section 4 table). |
| 14 | SDG 4 badge | Red "UN SDG 4 Quality Education" tile — "Democratising expert-level game dev guidance for self-taught learners globally." |
| 16 | Expert profile avatar "M.I." + education table | Madam Mas Idayu's credentials (Section 6). |
| 18 | Tool logos | Dart/Flutter, JSON, Forward Chaining diagram — the build stack. |
| 23 | Framework concept images | "Declarative Knowledge", "Data-Driven Architecture", "Decoupled architecture" (CMS↔API↔Front diagram). |
| 27 | **IndieGuide Expert System Architecture diagram** | The key build diagram. Boxes: Knowledge Base (IF-THEN production rules) + Fact Base / Working Memory (session facts) → Inference Engine (match → resolve → fire; forward + backward chaining) → Explanation Facility (answers how? / why?) → User Interface (step-by-step wizard + traffic-light report) → Indie Developer (non-expert end user). Side path: Domain Expert (Dr Mas Idayu) → Knowledge Acquisition → rules encoded into KB. |
| 29 | Rule-anatomy panels + "A REAL RULE" card | The R-ENG-01 example (Section 10.3). |
| 30 | MATCH / RESOLVE / FIRE panels | The IE loop (Section 10.6). |
| 32 | Conflict-order ladder | Scope → Engine → Performance → Mechanics (Section 10.8). |
| 34 | Gantt chart | Weeks 6–13 work packages (Section 12). |

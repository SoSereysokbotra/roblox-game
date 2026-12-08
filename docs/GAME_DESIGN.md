# Game Design Brief

**Status:** Draft for owner review  
**Owner:** Project owner  
**Last reviewed:** 2026-12-08

## 1. Chosen concept

**Working title:** Throw Food at Animals  
**Platform:** Roblox Studio  
**Genre direction:** Casual interaction / collection simulator  
**Player fantasy:** Make a satisfying throw, delight a funny animal, and build a collection of animal friends.

The player chooses a food, aims, throws it toward an animal, sees a reaction, earns a reward, and uses rewards to unlock or improve things. The interaction should read as playful feeding. Animals are never injured or treated as combat targets.

## 2. Originality and market note

The owner's research already lists **Throw Food For Animals** as a reference game. Its [Roblox listing](https://www.roblox.com/games/120219252362013/Throw-Food-For-Animals) describes throwing food to attract and collect animals, earning money from collected animals, buying better food, training throw power, and reaching new areas. That is a direct competitor with a highly overlapping title and loop.

This is a reason to make the player-animal interaction the center of our design. It is not a reason to copy the competitor's exact progression loop. The listing is a useful initial comparison; it is not a hands-on review or proof of what players like about that game.

### Differentiating hook (APPROVED 2026-12-08, D-01)

Give animals distinct personalities and food preferences. Players learn what each animal likes, then try to land a good throw to trigger a recognizable, funny reaction. Throwing should reward aim and timing; choosing food should reward observation and discovery.

This gives the loop two sources of mastery:

1. **Learn the animal:** discover its preferences and personality.
2. **Make the throw:** aim accurately and earn a better reaction/reward.

Avoid making “throw farther to collect rarer animals” the main differentiator, since that closely follows the competitor's public description.

## 3. Design pillars

1. **A good throw feels good:** clear aim preview, responsive release, readable flight, and satisfying hit feedback.
2. **Animals have character:** reactions should be expressive, harmless, and easy to recognize from a distance.
3. **Players understand the reward:** show why a reaction paid out and what the next unlock requires.
4. **Simple first, expandable later:** add foods and animals through reusable definitions and reaction rules, not bespoke systems for every item.
5. **Fair play:** progression is enjoyable without purchases; paid advantages are not part of the first playable version.

## 4. Proposed core loop

**Choose food → aim → throw → animal reacts → earn reward → learn/unlock/upgrade → try another interaction.**

The first throw should be understandable without a tutorial wall. Food choice, target, throw feedback, reaction, and reward should each be visible in the play space or concise UI.

## 5. First playable MVP (APPROVED 2026-12-08, D-02)

Approved as the MVP scope. Detailed sub-choices (for example animal count, starting foods, upgrade, unlock rule) are tracked as separate decisions in `GAME_DEVELOPMENT_SPEC.md` §11. Build the smallest version that tests whether throwing at expressive animals is fun:

- One compact, cheerful habitat.
- Three animals with different silhouettes or personalities.
- Three foods with simple, readable differences.
- A clear aim-and-throw control for desktop and touch.
- A small reaction set driven by hit quality and food preference; misses also get light feedback.
- Coins awarded by the server for a successful interaction, with a clear preference bonus.
- One useful throw upgrade and one animal unlock.
- Basic persistent progress before a public release. A throw-feel prototype may use temporary progress.
- A small shared multiplayer space only after the core interaction is reliable; no player-versus-player combat.

### MVP success questions

- Can a new player make a throw and understand the outcome quickly?
- Does aiming feel skillful rather than random or frustrating on mouse and touch?
- Do animal reactions make players want to try another food or animal?
- Is the reward understandable and motivating without making the interaction feel like a chore?

Do not add a large roster, several worlds, trading, rebirth, randomized paid rewards, daily streak pressure, leaderboards, or paid progression before these questions are answered.

## 6. Audience and session assumptions

**Audience (APPROVED 2026-12-08, D-03):** casual Roblox players looking for a funny, low-pressure collection game. Keep the tone family-friendly and controls accessible. Exact age segment, session length, and social features remain open until the owner chooses them and early playtests provide evidence.

## 7. Decisions awaiting owner input

| ID | Decision | Recommendation | Status |
|---|---|---|---|
| D-01 | Main differentiator | Animal personalities/preferences plus skillful throws and reactions | APPROVED 2026-12-08: owner approved the recommended hook to start P1 |
| D-02 | First playable scope | MVP in section 5 | APPROVED 2026-12-08: owner approved section 5 as the MVP scope; detailed sub-choices stay separate decisions in `GAME_DEVELOPMENT_SPEC.md` §11 |
| D-03 | Audience and device priority | Casual/family-friendly; design for touch and desktop from the first prototype | APPROVED 2026-12-08: touch and desktop are equal priorities from P1 (not mobile-first) |
| D-04 | Throw feel | Prototype a predictable, server-validated arc; keep visuals expressive | PROPOSED; validate in playtest |
| D-05 | Project source/sync workflow | Inspect existing Studio setup and choose a single source of truth before code scaffolding | APPROVED 2026-12-08: Rojo; the workspace is the source of truth for code (see `TECHNICAL_PLAN.md` §8) |
| D-06 | Multiplayer shape | Small shared habitat after single-player interaction works; no PvP in MVP | PROPOSED |

When the owner decides, change the status to `APPROVED` or `REJECTED` and add the date and brief rationale. Do not silently promote a proposal.

## 8. References and limits

- Owner-provided genre and systems research: useful brainstorming, but it contains no substantiated audience, competitor, retention, or development-potential measurements.
- [Throw Food For Animals on Roblox](https://www.roblox.com/games/120219252362013/Throw-Food-For-Animals): public listing used to flag the direct competitor and compare its stated loop. A full gameplay review has not been completed.

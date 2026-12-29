<h1 style="color: #d9a94b;">LH NameplateQuestInfo</h1>

<p>Add quest markers and available objective progress beside the health bars of relevant NPC nameplates, including Platynator nameplates.</p>

<p>See which nearby NPCs matter for your quests without searching through every tooltip. LH NameplateQuestInfo keeps its quest cues vertically centered on the visible health bar as the nameplate changes size.</p>

<h2 style="color: #73c9c4;">What it shows</h2>

<ul>
  <li>A yellow quest marker to the left of the health bar on relevant NPC nameplates.</li>
  <li>Readable, unfinished objective counters to the right of the health bar when progress is available.</li>
  <li>Separate switches for markers and progress, so you can keep just the part you want.</li>
  <li>Separate horizontal distances for each cue on normal and targeted nameplates.</li>
</ul>

<p>The addon uses information the game makes available. With QuestieDB installed and enabled, it also recognizes active quest creatures and item droppers when their unit tooltip omits the quest objective. If an objective counter is restricted or unavailable, it leaves that counter hidden rather than guessing.</p>

<p>Friendly NPCs with just one unfinished <code>0/1</code> objective do not get this addon's marker or counter. The game's quest icon, or one provided by another addon, can still identify them. This also covers conversation objectives that Forever records as monster objectives. Attackable targets and NPCs with multiple unfinished objectives keep their quest cues.</p>

<h2 style="color: #c78be6;">Settings</h2>

<p>With LH Tweaks installed, open <strong>Options → AddOns → LH Tweaks → LH NameplateQuestInfo</strong> to enable the addon, choose markers or progress, and set separate left and right distances from the health bar for normal and targeted nameplates. The targeted distances help keep both cues clear of Platynator's target indicators. Both cues stay vertically centered on the visible health bar. Without LH Tweaks, use <code>/lh_nameplatequestinfo on|off</code>. Your choices are saved per character. Blizzard nameplates need to be visible for the cues to appear.</p>

<h2 style="color: #73c9c4;">More LH addons</h2>

<p>Choose only the pieces you want. Most companion addons require LH Tweaks; LH NameplateQuestInfo also works without it.</p>

<ul>
  <li><strong>LH AuraBars:</strong> Compact bars for buffs, debuffs and spell cooldowns.</li>
  <li><strong>LH CooldownPulse:</strong> Flashes an ability icon when its cooldown finishes.</li>
  <li><strong>LH ExpBar:</strong> A minimal experience bar with rested XP.</li>
  <li><strong>LH HideMe:</strong> Hides selected parts of the default UI, individually or all at once.</li>
  <li><strong>LH JobsDone:</strong> Plays the Warcraft peasant voice when a quest is ready to turn in.</li>
  <li><strong>LH MailBags:</strong> Opens your bags at the mailbox, with optional closing.</li>
  <li><strong>LH MP5:</strong> Shows an estimated five-second timer on the player mana bar.</li>
  <li><strong>LH NameplateThreatColors:</strong> Colors Blizzard nameplates by threat and role.</li>
  <li><strong>LH PetStats:</strong> Shows hunter pet loyalty beside the pet portrait.</li>
  <li><strong>LH Range:</strong> Shows melee range, configurable spell-range zones for every class, and a live non-Mana resource bar in melee range.</li>
  <li><strong>LH BuffReminders:</strong> Reminds you when selected class buffs are missing.</li>
  <li><strong>LH Skills:</strong> Shows profession ranks in a movable compact bar.</li>
  <li><strong>LH Stats:</strong> Shows money, free bag slots and remaining ammo below the minimap.</li>
  <li><strong>LH SwingTimer:</strong> Shows main-hand and ranged swing timers below the player cast bar.</li>
  <li><strong>LH TinyDPS:</strong> Shows built-in damage meter data in a compact separate window.</li>
  <li><strong>LH Tweaks:</strong> Provides the shared settings hub plus chat, positioning, merchant and fishing tweaks.</li>
</ul>

<h2 style="color: #d9a94b;">Installation and feedback</h2>

<p><strong>LH Tweaks provides the settings page</strong> when installed alongside LH NameplateQuestInfo. The nameplate overlays also work without it. I made this for my own questing, but I hope it helps with yours. If an NPC is missing a marker or shows the wrong progress, please tell me in the CurseForge comments.</p>

<h2 style="color: #73c9c4;">Changelog</h2>

<p><strong>0.3.10 - Forever</strong></p>

<ul>
  <li>Fix quest cues sitting too low, overlapping Platynator's target arrows, or staying behind on screen after a Platynator update restricted which frames may anchor to its health bar.</li>
  <li>Draw cues on new nameplates once Platynator has built its bar, so they no longer jump outward shortly after appearing.</li>
</ul>

<p><strong>0.3.9 - Forever</strong></p>

<ul>
  <li>Use QuestieDB to match active creature and item objectives to NPCs across quests, instead of a fixed Bad Medicine NPC list.</li>
</ul>

<p><strong>0.3.8 - Forever</strong></p>

<ul>
  <li>Show Jungle Remedy progress for Kurzen Medicine Men while Bad Medicine is active, even when their unit tooltip has no quest objective.</li>
</ul>

<p><strong>0.3.7 - Forever</strong></p>

<ul>
  <li>Read structured quest objective counters from NPC tooltips, including collection targets whose displayed text has no counter.</li>
  <li>Add <code>/lh_nameplatequestinfo debug</code> to inspect the targeted NPC's quest tooltip data.</li>
</ul>

<p><strong>0.3.6 - Forever</strong></p>

<ul>
  <li>Recognize collection targets whose NPC tooltip names the quest item without showing its counter; use the matching active quest objective for progress.</li>
</ul>

<p><strong>0.3.5 - Forever</strong></p>

<ul>
  <li>Also hide both overlays for friendly NPCs with a single unfinished 0/1 objective, including Forever conversation quests classified as monster objectives.</li>
</ul>

<p><strong>0.3.4 - Forever</strong></p>

<ul>
  <li>Hide this addon's quest marker and objective counter for friendly NPCs whose only visible objective is a conversation or quest event.</li>
</ul>

<p><strong>0.3.3 - Forever</strong></p>

<ul>
  <li>Do not show the yellow objective marker beside friendly quest turn-in NPCs when they have no unfinished objective.</li>
</ul>

<p><strong>0.3.2 - Forever</strong></p>

<ul>
  <li>Quest markers and objective progress now stay vertically centered on the visible health bar, including when Platynator scales a targeted nameplate.</li>
  <li>Added separate left and right distance settings for normal and targeted nameplates, so the cues can clear Platynator's target indicators.</li>
</ul>

<p><strong>0.3.1 - Forever</strong></p>

<ul>
  <li>Nameplate quest markers and progress now work without LH Tweaks; install LH Tweaks to get the settings page.</li>
</ul>

<hr>
<p><sup>*</sup> Implemented with the help of Codex and GPT-6-SOL. Quest data can vary; please report anything that does not work as expected.</p>

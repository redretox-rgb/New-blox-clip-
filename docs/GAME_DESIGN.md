# 🎬 Viral Life: Game Design Doc

> Working title: **Viral Life** (naam baad mein badal sakte hain)
> Platform: Roblox | Genre: Life Simulator + Tycoon + Brainrot collection

---

## 1. Ek line mein game

**Ek chhote kamre se shuru karo, apni creator lifestyle chuno, real-life jaise giveaways aur events karo, brainrot items collect karo, aur duniya ke sabse bade creator bano.**

### Ye game alag kyun hai
1. **Creator archetypes**: har character ki alag lifestyle aur alag gameplay
2. **Real-life activities**: sirf upload nahi, duniya mein jaake giveaways aur challenges
3. **Brainrot items**: Level 6 ke baad har item pagal brainrot version ban jata hai 🧠

---

## 2. Naam aur IP rules (zaroori ⚠️)

- Kisi bhi real YouTuber ka **naam, naam ka pun, chehra, logo ya exact catchphrase** use nahi karna
- Real videos scene-by-scene recreate nahi karne
- Characters **original archetypes** hain. Hint sirf vibe, colour, content style aur mannerisms se
- "IYKYK" feel sirf **easter eggs aur secret badges** mein, character naamon ke saath nahi
- Brainrot naam bhi **apne original** (doosre games ke brainrot characters copy nahi)

---

## 3. Game start flow

1. **Welcome Screen** (5 sec): "Ek chhote kamre se shuru karo... aur duniya ke sabse bade YouTuber bano! 🏆"
2. **3 Tutorial Slides** (Skip button ke saath)
   - 🎭 Apna creator choose karo
   - 🎥 Videos shoot karo, upload karo, views kamao
   - 💰 Paisa kamao, upgrade karo, LEGEND bano
3. **Character Select**: naam, tagline, content, gameplay, dream, difficulty, "Most Popular" tag, Quick Start button, "baad mein switch kar sakte ho" note
4. **Guided Tutorial**: chamakta arrow + 5 tasks (camera → shoot → edit → upload → views). Pehla reward 2-3 minute mein
5. **Help after tutorial**: ❓ Help button, 🎯 Next Goal bar, first-time tips, mentor NPC "Manager Mike"

---

## 4. Characters (Creator Archetypes)

| Character | Vibe | Signature activities | Dream |
|---|---|---|---|
| 💸 Captain Giveaway | Mega challenges, paisa baantna | NPC giveaways, challenge events, set builder, charity | Private island |
| ⚡ Hype Lord | Loud, hyper streamer | Live streams, IRL streams, fan meetups | Stadium meetup |
| 🎮 Sergeant Snipe | Gaming king | Tournaments, gaming setup, esports team | Esports team owner |
| ✈️ Miss Passport | Travel vlogs | Countries explore karna, hidden spots | 7 continents |
| 🔥 Sir Roasts-a-Lot | Chill roaster | Skits, roast battle stage | Comedy tour |
| 🧪 Doctor Boom | Experiments | Lab, blasts 💥 | Khud ki mega lab |

**MVP mein sirf Captain Giveaway playable hai.** Baaki "Coming Soon" dikhenge.

---

## 5. Core Loop

```
💰 Paisa ──► 🎁 Giveaways / 🏆 Events / 🏗️ Sets
                     │
                     ▼
            🎥 Recorded content (quality score)
                     │
                     ▼
            📤 Upload → 👀 Views + ⭐ Reputation
                     │
                     ▼
            💰 Aur zyada paisa → aur bada event 🔁
```

**Views formula (draft):**
`Views = Base × Quality × Thumbnail × LocationBonus × TrendBonus × (1 + Subscribers/1000) × Reputation`

---

## 6. Captain Giveaway: Activities

1. **🎁 NPC Giveaways**: NPC ke paas jao → [E] Give. Gift bada (paisa → phone → car → ghar), to reaction bada aur views zyada. Brainrot gift diya to NPC brainrot ban jata hai
2. **🏆 Challenge Events** (Event Board se):
   - ⭕ Last to Leave the Circle (**MVP**)
   - ✋ Hand on the Car
   - 🏃 Survive the Obby
   - 🧱 Hide & Seek in Mansion
3. **🏗️ Video Set Builder**: khaali Studio Plot pe props lagao (stage, cages, money pile)
4. **🌱 Charity Missions**: reputation ⭐ badhati hain

---

## 7. Career Eras (~24 hr total)

| Era | Naam | Subs | Approx time | Reward |
|---|---|---|---|---|
| 1 | Bedroom Days | 0 → 1K | ~2 hr | Webcam, city unlock |
| 2 | First Viral Video | 1K → 100K | ~4 hr | 🥈 Silver Play Button |
| 3 | Going Full-Time | 100K → 1M | ~6 hr | 🥇 Gold Play Button |
| 4 | Big Budget Era | 1M → 10M | ~6 hr | 💎 Diamond Play Button |
| 5 | Legend Status | 10M → 100M | ~6 hr | 🏆 Legend trophy, island |

Progress har time auto-save hoga. Har session mein kuch naya unlock ho.

---

## 8. Brainrot Item Tiers

| Level | Tier | Feel |
|---|---|---|
| 1-5 | ⚪ Normal | Real-life items |
| 6-7 | 🟣 Brainrot | Funny Italian-style naam, ajeeb look |
| 8-9 | 🟡 Mega Brainrot | Bade effects, sound, animation |
| 10 | 🌈 Secret / God Brainrot | Ultra rare, server-wide announcement |

### Examples
- **Camera**: Phone → Webcam → Vlog Cam → DSLR → Cinema Cam → 🟣 Cameriono Standinino → 🟣 Flashino Blindolini → 🟡 Zoomzilla Lensosauro → 🌈 Il Cinematico Supremo
- **Mic**: 🟣 Microfono Screamatello, 🌈 Bassolini Earthquakino
- **PC**: 🟣 Computeroni Lagolini, 🟡 Keyboardo Spaghettino
- **Travel**: 🟣 Scooterino Turbolini, 🌈 Jetto Privato Bananino
- **Team**: 🟣 Editorino Sleepolini, 🟡 Thumbnail Shockface Maestro
- **Ghar**: 🟣 Mansionelli Bouncino

### Viral features
- 📖 Brainrot Index (collection book)
- 📢 Rare unlock server announcement
- Brainrot gear se thumbnails aur NPC reactions bhi brainrot ho jaate hain
- 🔄 Trading (later)

---

## 9. Monetization (Robux)

| Item | Type |
|---|---|
| 2x Views | Game Pass |
| VIP Studio | Game Pass |
| Hire Editor (auto-edit, passive income) | Game Pass |
| Private Jet (fast travel) | Game Pass |
| Money Pack | Dev Product |
| Viral Boost (agla video pakka viral) | Dev Product |
| Skip Era | Dev Product |
| Brainrot Lucky Boost | Dev Product (**odds % dikhana zaroori**) |
| Premium creator (7th character) | Game Pass |

**Rule:** free player bhi poora game complete kar sake. Robux sirf speed-up ke liye ho.

---

## 10. IYKYK Easter Eggs

- Hidden rooms (chocolate bars ka dher, "Counting to 100K..." wall)
- Secret badges: "Bark Mode", "Never Show Your Face"
- Loading screen tips with 😏
- Kabhi officially confirm nahi karna ki kaun kiska inspiration hai

---

## 11. Roadmap

| Phase | Content |
|---|---|
| **MVP** | Welcome + slides + character select ✅, save system ✅, Era 1 bedroom: record → edit → upload → views/money ✅, gear shop ✅, tutorial ✅ · Baaki: 1 shehar, NPC giveaways, Last to Leave the Circle |
| Update 1 | Set Builder + 2 challenges + Brainrot tier 6-7 |
| Update 2 | Hype Lord character |
| Update 3+ | Baaki characters, trading, eras 3-5 |

---

## 12. Launch & Marketing (budget ₹1000)

- Publish free hai. Public launch ke liye **ID verification + 2FA + Maturity Questionnaire** (target: Minimal/Mild)
- Free marketing: TikTok/Shorts/Reels clips, devlog channel, Discord, chhote creators
- ₹1000: launch se pehle ₹0. Baad mein ₹500 launch giveaway, ₹500 test ad (sirf jab retention achhi ho)
- Track karo: session time 10+ min, Day-1 retention 10%+, likes 80%+

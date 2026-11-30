# 🎬 Viral Life (Roblox)

Ek chhote kamre se shuru karo, apni creator lifestyle chuno, aur duniya ke sabse bade creator bano! 🧠💸

Poora game plan: [`docs/GAME_DESIGN.md`](docs/GAME_DESIGN.md)

## ✅ Abhi tak kya bana hai
- 🎬 Welcome Screen + 3 Tutorial Slides + Character Select (6 creators, abhi sirf **Captain Giveaway** playable)
- 💾 Save system + leaderboard
- 🏠 **Ghar** (code se banta hai): Bedroom + 🍳 Kitchen + 🚿 Washroom
- 🛏️ **Era 1: Bedroom Days**
  - 📷 Camera desk pe E → camera haath mein → 🔴 RECORD (button / R / click) → timing mini-game
  - 💻 PC: boot → desktop → **ViewTube** Studio → Upload → thumbnail + title → Publish → progress
  - 👀 Views/subs/money PC se udte hue aate hain, 4% chance video VIRAL 🚀
  - 🛒 SHOP: 💵 Gear (11 categories × 8 levels, NOOB → ULTRA BRAINROT 🌈, room mein dikhta hai) + 💎 Exclusive (Robux)
  - 📋 TASKS: Era progress, current task, milestones with CLAIM rewards
  - 📌 5-step tutorial with marker
  - 📊 Stats top-right corner (Subscribers, Money, Views)

## 📁 Files kahan jaati hain

| Repo file | Roblox Studio mein kahan | Type |
|---|---|---|
| `src/shared/Characters.lua` | ReplicatedStorage → Folder **Shared** → **Characters** | ModuleScript |
| `src/shared/Config.lua` | ReplicatedStorage → Folder **Shared** → **Config** | ModuleScript |
| `src/server/PlayerData.lua` | ServerScriptService → Folder **Server** → **PlayerData** | ModuleScript |
| `src/server/MapBuilder.lua` | ServerScriptService → Folder **Server** → **MapBuilder** | ModuleScript |
| `src/server/VideoService.lua` | ServerScriptService → Folder **Server** → **VideoService** | ModuleScript |
| `src/server/StoreService.lua` | ServerScriptService → Folder **Server** → **StoreService** | ModuleScript |
| `src/server/Main.server.lua` | ServerScriptService → Folder **Server** → **Main** | Script |
| `src/client/IntroUI.client.lua` | StarterPlayer → StarterPlayerScripts → **IntroUI** | LocalScript |
| `src/client/GameUI.client.lua` | StarterPlayer → StarterPlayerScripts → **GameUI** | LocalScript |

**Type yaad rakhne ka rule:** sirf `.lua` = ModuleScript, `.server.lua` = Script, `.client.lua` = LocalScript

## 💎 Robux items set karna
Shop ke **EXCLUSIVE** tab ke items (Double Views, Double Money, VIP Creator, Viral Boost, Cash Pack) tab kaam karenge jab:
1. Game publish ho chuka ho
2. Creator Hub → apna game → **Monetization → Passes** mein 3 Game Passes banao (Double Views, Double Money, VIP Creator)
3. **Monetization → Developer Products** mein 2 products banao (Viral Boost, Cash Pack)
4. Har ek ka **ID** copy karke `src/shared/Config.lua` mein `Id = 0` ki jagah daalo, aur `Price` bhi wahi rakho jo Creator Hub pe set kiya

Jab tak `Id = 0` hai, button dabane pe "Not set up yet" aayega.

## 🎨 Shop cards mein apni images lagana
Shop ke cards abhi emoji dikhate hain. Pro look ke liye har item ki image banao (AI image tool, ya kisi artist se),
**PNG transparent background** ke saath, phir:
1. Creator Hub → **Creations → Development Items → Images** → Upload
2. Image ka **Asset ID** copy karo
3. `src/shared/Config.lua` mein `Config.GearImages` mein daalo: `["Camera_2"] = "rbxassetid://123..."`

## ⚙️ Game balance
Saare numbers (views, prices, eras, video titles) `src/shared/Config.lua` mein hain. Game easy/hard karna ho to wahi badlo.

## 🛠️ Studio mein kaise lagayein

### Option A: Copy-paste (beginners ke liye)
1. GitHub Desktop mein repo **Fetch/Pull** karo, branch `claude/roblox-game-design-a6pe2i` select karo
2. Roblox Studio kholo → **New → Baseplate**
3. **Explorer** window kholo (View → Explorer) aur **Properties** bhi (View → Properties)
4. Upar wali table ke hisaab se Folders aur Scripts banao:
   - Kisi cheez pe right-click → **Insert Object** → Folder / Script / LocalScript / ModuleScript
   - Naam **bilkul same** rakho (capital letters bhi), jaise `Shared`, `Characters`
5. Har script mein VS Code se file ka poora code copy karke paste karo (purana `print("Hello world!")` hata do)
6. ▶ **Play** dabao!

### Option B: Rojo (auto-sync, pro tareeka)
1. Rokit install karo, phir repo folder mein: `rokit install`
2. Studio mein **Rojo plugin** install karo
3. Repo folder mein: `rojo serve`
4. Studio → Plugins → Rojo → **Connect**

### 💾 Save system Studio mein test karna
1. Game ko ek baar **File → Publish to Roblox** karo
2. **Game Settings → Security → Enable Studio Access to API Services** ON karo

Iske bina bhi game chalega, bas progress save nahi hogi (Output mein warning aayegi).

### 🔁 Intro dobara dekhna hai?
Character choose karne ke baad intro skip ho jata hai. Dobara dekhna ho to `PlayerData.lua` mein `DATASTORE_NAME` badal do (jaise `_v1` → `_v2`). Isse sabka data naye sire se shuru hoga, isliye ye sirf testing ke liye karna.

## 🌍 Language
Game ka saara text (jo players dekhte hain) **English** mein hai, taaki Roblox auto-translate use doosri bhashaon mein badal sake. Code ke comments Hinglish mein hain, sirf developers ke liye.

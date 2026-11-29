-- Characters (ModuleScript)
-- Saare creator archetypes yahan define hain.
-- Naya character add karna ho to List mein ek naya table daal do.

local Characters = {}

Characters.List = {
	{
		Id = "CaptainGiveaway",
		Name = "Captain Giveaway",
		Emoji = "💸",
		Tagline = "Make money... then give it ALL away!",
		Content = "Mega challenges, giveaways",
		Gameplay = "Challenge mini-games, crowd events",
		Dream = "Your own private island",
		Difficulty = 2,
		Color = Color3.fromRGB(40, 140, 255),
		Available = true,
		Recommended = true,
		Tag = "🔥 Most Popular",
	},
	{
		Id = "HypeLord",
		Name = "Hype Lord",
		Emoji = "⚡",
		Tagline = "Full volume. Full energy. Full LIVE!",
		Content = "Hype livestreams, IRL streams",
		Gameplay = "Live chat events, fan chases",
		Dream = "Stadium fan meetup",
		Difficulty = 3,
		Color = Color3.fromRGB(255, 170, 0),
		Available = false,
		Tag = "🔒 Coming Soon",
	},
	{
		Id = "SergeantSnipe",
		Name = "Sergeant Snipe",
		Emoji = "🎮",
		Tagline = "From a cheap phone to esports glory!",
		Content = "Mobile gaming, tournaments",
		Gameplay = "Tournaments, gaming setup",
		Dream = "Your own esports team",
		Difficulty = 3,
		Color = Color3.fromRGB(230, 50, 50),
		Available = false,
		Tag = "🔒 Coming Soon",
	},
	{
		Id = "MissPassport",
		Name = "Miss Passport",
		Emoji = "✈️",
		Tagline = "A new country every week!",
		Content = "Travel vlogs, adventure",
		Gameplay = "Explore maps, hidden spots",
		Dream = "Visit all 7 continents",
		Difficulty = 2,
		Color = Color3.fromRGB(0, 200, 160),
		Available = false,
		Tag = "🔒 Coming Soon",
	},
	{
		Id = "SirRoastsALot",
		Name = "Sir Roasts-a-Lot",
		Emoji = "🔥",
		Tagline = "Chill voice. Savage roasts.",
		Content = "Skits, roasts",
		Gameplay = "Skit recording, roast battles",
		Dream = "Comedy world tour",
		Difficulty = 4,
		Color = Color3.fromRGB(255, 90, 40),
		Available = false,
		Tag = "🔒 Coming Soon",
	},
	{
		Id = "DoctorBoom",
		Name = "Doctor Boom",
		Emoji = "🧪",
		Tagline = "Science + BOOM = Views!",
		Content = "Experiments, blasts",
		Gameplay = "Lab experiments, explosions",
		Dream = "Your own mega lab",
		Difficulty = 4,
		Color = Color3.fromRGB(150, 80, 255),
		Available = false,
		Tag = "🔒 Coming Soon",
	},
}

Characters.DifficultyNames = { "Very Easy", "Easy", "Medium", "Hard", "Expert" }

Characters.ById = {}
for index, character in Characters.List do
	character.Index = index
	Characters.ById[character.Id] = character
end

function Characters.Get(id)
	return Characters.ById[id]
end

-- Quick Start ke liye: recommended + available character
function Characters.GetRecommended()
	for _, character in Characters.List do
		if character.Available and character.Recommended then
			return character
		end
	end
	for _, character in Characters.List do
		if character.Available then
			return character
		end
	end
	return Characters.List[1]
end

return Characters

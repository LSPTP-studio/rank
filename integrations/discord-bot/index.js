import { Client, GatewayIntentBits, EmbedBuilder, REST, Routes, SlashCommandBuilder } from "discord.js";

const token = process.env.DISCORD_TOKEN;
const clientId = process.env.DISCORD_CLIENT_ID;
const api = (process.env.GASMP_API_URL || "https://rank-gasmp.pages.dev").replace(/\/$/, "");
if (!token || !clientId) throw new Error("Set DISCORD_TOKEN and DISCORD_CLIENT_ID.");

const commands = [
  new SlashCommandBuilder().setName("rank").setDescription("Look up a GASMP Arena player")
    .addStringOption(o => o.setName("username").setDescription("Arena username").setRequired(true)),
  new SlashCommandBuilder().setName("leaderboard").setDescription("Show the GASMP Arena top ten")
    .addStringOption(o => o.setName("region").setDescription("Global, Asia, Europe, North America, India, Oceania").setRequired(false)),
  new SlashCommandBuilder().setName("compare").setDescription("Compare two Arena players")
    .addStringOption(o => o.setName("first").setDescription("First username").setRequired(true))
    .addStringOption(o => o.setName("second").setDescription("Second username").setRequired(true))
].map(x => x.toJSON());

const rest = new REST({ version: "10" }).setToken(token);
await rest.put(Routes.applicationCommands(clientId), { body: commands });

const client = new Client({ intents: [GatewayIntentBits.Guilds] });
async function player(username) {
  const res = await fetch(api + "/api/public/player?name=" + encodeURIComponent(username));
  const data = await res.json();
  if (!res.ok) throw new Error(data.error || "Player lookup failed.");
  return data.player;
}
function card(p) {
  return new EmbedBuilder().setColor(0x9b7cff).setTitle(p.display_name || p.username)
    .setDescription("**" + (p.rank || "Unranked") + "** · " + (p.stars || 0) + "/" + (p.stars_required || 5) + " ★")
    .addFields(
      { name: "Record", value: (p.wins || 0) + "W / " + (p.losses || 0) + "L", inline: true },
      { name: "MMR", value: String(p.mmr || 1000), inline: true },
      { name: "Points", value: String(p.points || 0), inline: true },
      { name: "Region", value: p.region || "Unknown", inline: true }
    ).setFooter({ text: "GASMP Arena · Play fair. Respect everyone." });
}
client.once("ready", () => console.log("GASMP Arena bot ready as " + client.user.tag));
client.on("interactionCreate", async interaction => {
  if (!interaction.isChatInputCommand()) return;
  await interaction.deferReply();
  try {
    if (interaction.commandName === "rank") {
      const p = await player(interaction.options.getString("username", true));
      return interaction.editReply({ embeds: [card(p)] });
    }
    if (interaction.commandName === "leaderboard") {
      const region = interaction.options.getString("region") || "Global";
      const res = await fetch(api + "/api/public/leaderboard?region=" + encodeURIComponent(region));
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Leaderboard unavailable.");
      const description = data.players.map((p, i) =>
        "**#" + (i + 1) + " " + p.username + "** — " + (p.rank || "Unranked") +
        " · " + (p.stars || 0) + "★ · " + p.wins + "W/" + p.losses + "L"
      ).join("\n") || "No ranked players yet.";
      return interaction.editReply({ embeds: [new EmbedBuilder().setColor(0x9b7cff)
        .setTitle("GASMP Arena · " + region).setDescription(description)] });
    }
    if (interaction.commandName === "compare") {
      const [a, b] = await Promise.all([
        player(interaction.options.getString("first", true)),
        player(interaction.options.getString("second", true))
      ]);
      return interaction.editReply({ embeds: [card(a), card(b)] });
    }
  } catch (error) {
    return interaction.editReply({ content: error.message || "Arena API error.", embeds: [] });
  }
});
client.login(token);

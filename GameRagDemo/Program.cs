using System;
using System.Threading.Tasks;
using GameRagKit;
using GameRagDemo;
using YamlDotNet.Serialization;
using YamlDotNet.Serialization.NamingConventions;

class Program
{
    static async Task Main(string[] args)
    {
        Console.WriteLine("=== GameRagKit NPC Demo ===");
        Console.WriteLine("Comparing a dumb script-only NPC vs a GameRagKit NPC.\n");
        Console.WriteLine("Ask things like:");
        Console.WriteLine("  - \"What time do you close the forge?\"");
        Console.WriteLine("  - \"Is it safe near the East Gate at night?\"");
        Console.WriteLine("  - \"How can I prepare for the goblin raids?\"");
        Console.WriteLine("Press ENTER on an empty line to quit.\n");

        GameRagKit.NpcAgent npc;
        try
        {
            var yamlPath = args.Length > 0 ? args[0] : "NPCs/blacksmith.yaml";
            var yamlContent = System.IO.File.ReadAllText(yamlPath);
            Console.WriteLine($"[DEBUG] YAML file read successfully. Length: {yamlContent.Length} bytes");
            Console.WriteLine($"[DEBUG] Attempting to deserialize...");
            
            // Use wrapper class to deserialize YAML
            var deserializer = new DeserializerBuilder()
                .WithNamingConvention(UnderscoredNamingConvention.Instance)
                .Build();
            
            var configWrapper = deserializer.Deserialize<NpcConfigWrapper>(yamlContent);
            Console.WriteLine($"[DEBUG] YAML deserialized successfully!");
            Console.WriteLine($"[DEBUG] Persona ID: {configWrapper.Persona.Id}");
            
            // Now convert to NpcConfig - this is a workaround for the deserialization issue
            // For now, just load directly with GameRAGKit
            npc = await GameRAGKit.Load(yamlPath);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error loading NPC config: {ex}");
            Console.WriteLine($"Stack trace: {ex.StackTrace}");
            throw;
        }

        npc.UseEnv();

        try
        {
            await npc.EnsureIndexAsync();
        }
        catch (Exception ex)
        {
            Console.WriteLine($"[WARNING] Could not initialize vector index (DB connection issue): {ex.Message}");
            Console.WriteLine($"[INFO] Continuing with cloud-only NPC (no RAG context retrieval)");
        }

        while (true)
        {
            Console.Write("\nPlayer> ");
            var question = Console.ReadLine();
            if (string.IsNullOrWhiteSpace(question))
                break;

            var naiveReply = NaiveBlacksmithBrain.Reply(question);
            Console.WriteLine($"Dumb NPC> {naiveReply}");

            try
            {
                var reply = await npc.AskAsync(
                    question,
                    new AskOptions(Importance: 0.8)
                );

                Console.WriteLine($"Smart NPC> {reply.Text}");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Smart NPC> [Error: {ex.Message}]");
            }
        }

        Console.WriteLine("\nDemo finished.");
    }
}

static class NaiveBlacksmithBrain
{
    public static string Reply(string question)
    {
        if (question == null) return "I don't have anything to say.";

        if (question.Contains("sword", StringComparison.OrdinalIgnoreCase) ||
            question.Contains("weapon", StringComparison.OrdinalIgnoreCase))
        {
            return "I sell swords and weapons.";
        }

        if (question.Contains("goblin", StringComparison.OrdinalIgnoreCase))
        {
            return "Goblins are dangerous, be careful.";
        }

        if (question.Contains("gate", StringComparison.OrdinalIgnoreCase))
        {
            return "The gate is over there.";
        }

        return "I'm just a blacksmith. I hammer metal, that's all.";
    }
}

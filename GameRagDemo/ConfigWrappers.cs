using System.Collections.Immutable;
using YamlDotNet.Serialization;

namespace GameRagDemo;

// Workaround for GameRagKit record deserialization issue
// These classes have parameterless constructors to work with YamlDotNet

[YamlSerializable]
public class PersonaConfigWrapper
{
    [YamlMember(Alias = "id")] public string Id { get; set; } = string.Empty;
    [YamlMember(Alias = "system_prompt")] public string SystemPrompt { get; set; } = string.Empty;
    [YamlMember(Alias = "traits")] public List<string> Traits { get; set; } = new();
    [YamlMember(Alias = "style")] public string? Style { get; set; }
    [YamlMember(Alias = "region_id")] public string? RegionId { get; set; }
    [YamlMember(Alias = "faction_id")] public string? FactionId { get; set; }
    [YamlMember(Alias = "world_id")] public string? WorldId { get; set; }
}

[YamlSerializable]
public class SourceConfigWrapper
{
    [YamlMember(Alias = "file")] public string File { get; set; } = string.Empty;
    [YamlMember(Alias = "tier")] public string? Tier { get; set; }
    [YamlMember(Alias = "metadata")] public Dictionary<string, string>? Metadata { get; set; }
}

[YamlSerializable]
public class RagConfigWrapper
{
    [YamlMember(Alias = "sources")] public List<SourceConfigWrapper> Sources { get; set; } = new();
    [YamlMember(Alias = "chunk_size")] public int ChunkSize { get; set; } = 450;
    [YamlMember(Alias = "overlap")] public int Overlap { get; set; } = 60;
    [YamlMember(Alias = "top_k")] public int TopK { get; set; } = 4;
    [YamlMember(Alias = "reranker")] public string? Reranker { get; set; }
    [YamlMember(Alias = "filters")] public Dictionary<string, string>? Filters { get; set; }
}

[YamlSerializable]
public class RoutingConfigWrapper
{
    [YamlMember(Alias = "mode")] public string Mode { get; set; } = "hybrid";
    [YamlMember(Alias = "strategy")] public string Strategy { get; set; } = "importance_weighted";
    [YamlMember(Alias = "default_importance")] public double DefaultImportance { get; set; } = 0.2;
    [YamlMember(Alias = "cloud_fallback_on_miss")] public bool CloudFallbackOnMiss { get; set; } = true;
}

[YamlSerializable]
public class LocalProviderConfigWrapper
{
    [YamlMember(Alias = "engine")] public string Engine { get; set; } = "ollama";
    [YamlMember(Alias = "chat_model")] public string? ChatModel { get; set; }
    [YamlMember(Alias = "embed_model")] public string? EmbedModel { get; set; }
    [YamlMember(Alias = "endpoint")] public string? Endpoint { get; set; }
}

[YamlSerializable]
public class CloudProviderConfigWrapper
{
    [YamlMember(Alias = "provider")] public string Provider { get; set; } = "openai";
    [YamlMember(Alias = "chat_model")] public string? ChatModel { get; set; }
    [YamlMember(Alias = "embed_model")] public string? EmbedModel { get; set; }
    [YamlMember(Alias = "endpoint")] public string? Endpoint { get; set; }
}

[YamlSerializable]
public class ProvidersConfigWrapper
{
    [YamlMember(Alias = "routing")] public RoutingConfigWrapper Routing { get; set; } = new();
    [YamlMember(Alias = "local")] public LocalProviderConfigWrapper? Local { get; set; }
    [YamlMember(Alias = "cloud")] public CloudProviderConfigWrapper? Cloud { get; set; }
}

[YamlSerializable]
public class NpcConfigWrapper
{
    [YamlMember(Alias = "persona")] public PersonaConfigWrapper Persona { get; set; } = new();
    [YamlMember(Alias = "rag")] public RagConfigWrapper Rag { get; set; } = new();
    [YamlMember(Alias = "providers")] public ProvidersConfigWrapper Providers { get; set; } = new();
}

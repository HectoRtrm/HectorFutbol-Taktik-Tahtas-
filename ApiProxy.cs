using System.Collections.Concurrent;
using System.Net.Http;
using System.Text.Json;
using Microsoft.Web.WebView2.Core;

namespace HectorFutbol;

// WebView2 <-> C# köprüsü: JS chrome.webview.postMessage ile istek yollar,
// C# HttpClient ile API-Football'a gider ve cevabı geri postalar.
public sealed class ApiProxy : IDisposable
{
    private const string ApiRoot = "https://v3.football.api-sports.io";
    private readonly HttpClient _http = new() { Timeout = TimeSpan.FromSeconds(25) };
    private readonly ConcurrentDictionary<string, (string Body, int Status, DateTime Expires)> _cache = new();
    private readonly string _apiKey;

    public ApiProxy()
    {
        // 1) Gömülü anahtar (api_key.txt ile derlenmişse)  2) appsettings.json (yedek)
        _apiKey = SecretStore.Get().Trim();
        if (string.IsNullOrWhiteSpace(_apiKey))
        {
            var settingsPath = Path.Combine(AppContext.BaseDirectory, "appsettings.json");
            if (File.Exists(settingsPath))
            {
                using var doc = JsonDocument.Parse(File.ReadAllText(settingsPath));
                _apiKey = doc.RootElement.TryGetProperty("ApiFootballKey", out var key) ? (key.GetString() ?? "").Trim() : "";
            }
        }
        if (string.IsNullOrWhiteSpace(_apiKey) || _apiKey.Contains("BURAYA"))
            throw new InvalidOperationException("API anahtarı bulunamadı. api_key.txt ile derle veya appsettings.json içine yaz.");
    }

    public void Register(CoreWebView2 core)
    {
        core.WebMessageReceived += async (_, e) =>
        {
            int id = 0;
            try
            {
                using var msg = JsonDocument.Parse(e.WebMessageAsJson.StartsWith("\"")
                    ? JsonSerializer.Deserialize<string>(e.WebMessageAsJson)!
                    : e.WebMessageAsJson);
                id = msg.RootElement.GetProperty("id").GetInt32();
                var path = msg.RootElement.GetProperty("path").GetString() ?? "";
                var (status, body) = await FetchAsync(path);
                Reply(core, id, status, body, null);
            }
            catch (Exception ex)
            {
                Reply(core, id, 502, "", ex.GetType().Name + ": " + ex.Message);
            }
        };
    }

    private async Task<(int, string)> FetchAsync(string path)
    {
        if (!path.StartsWith("/") || path.Contains("..") || path.Contains("://"))
            return (400, "{\"errors\":{\"request\":\"Bad path\"}}");

        if (_cache.TryGetValue(path, out var c) && c.Expires > DateTime.UtcNow)
            return (c.Status, c.Body);

        using var req = new HttpRequestMessage(HttpMethod.Get, ApiRoot + path);
        req.Headers.TryAddWithoutValidation("x-apisports-key", _apiKey);
        req.Headers.TryAddWithoutValidation("Accept", "application/json");
        using var res = await _http.SendAsync(req);
        var body = await res.Content.ReadAsStringAsync();
        var status = (int)res.StatusCode;
        // Sadece hatasız (errors boş) cevapları önbelleğe al.
        if (res.IsSuccessStatusCode && !body.Contains("\"errors\":{\""))
            _cache[path] = (body, status, DateTime.UtcNow.AddMinutes(20));
        return (status, body);
    }

    private static void Reply(CoreWebView2 core, int id, int status, string body, string? error)
    {
        var json = JsonSerializer.Serialize(new { id, status, body, error });
        core.PostWebMessageAsString(json);
    }

    public void Dispose() => _http.Dispose();
}

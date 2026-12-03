using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Options;
using VaxStock.Models;

namespace VaxStock.Services.TroLyAi;

/// <summary>
/// Trừu tượng hóa mô hình ngôn ngữ. TroLyAiService chỉ biết "gửi hướng dẫn + câu hỏi, nhận văn bản";
/// muốn đổi nhà cung cấp AI chỉ cần viết lớp khác cài đặt interface này.
/// </summary>
public interface IMoHinhNgonNgu
{
    Task<string> Hoi(string huongDan, IReadOnlyList<TinNhanAi> hoiThoai);
    Task<string> Hoi(string huongDan, string noiDung) =>
        Hoi(huongDan, new[] { new TinNhanAi { VaiTro = "user", NoiDung = noiDung } });
}

/// <summary>Gọi Anthropic Messages API.</summary>
public class AnthropicMoHinh : IMoHinhNgonNgu
{
    private readonly IHttpClientFactory _http;
    private readonly CauHinhAi _cauHinh;

    public AnthropicMoHinh(IHttpClientFactory http, IOptions<CauHinhAi> cauHinh)
    {
        _http = http;
        _cauHinh = cauHinh.Value;
    }

    public async Task<string> Hoi(string huongDan, IReadOnlyList<TinNhanAi> hoiThoai)
    {
        var khoa = _cauHinh.ApiKey;
        if (string.IsNullOrWhiteSpace(khoa)) khoa = Environment.GetEnvironmentVariable("ANTHROPIC_API_KEY");
        if (string.IsNullOrWhiteSpace(khoa))
            throw new LoiNghiepVu("Chưa cấu hình khóa API: điền Anthropic:ApiKey trong appsettings.json hoặc đặt biến môi trường ANTHROPIC_API_KEY.");

        var client = _http.CreateClient("Gemini");
        client.Timeout = TimeSpan.FromSeconds(60);
        using var yeuCau = new HttpRequestMessage(HttpMethod.Post, "https://api.anthropic.com/v1/messages");
        yeuCau.Headers.Add("x-api-key", khoa);
        yeuCau.Headers.Add("anthropic-version", "2023-06-01");
        yeuCau.Content = JsonContent.Create(new
        {
            model = _cauHinh.Model,
            max_tokens = 1500,
            system = huongDan,
            messages = hoiThoai.Select(t => new
            {
                role = t.VaiTro == "model" ? "assistant" : "user",
                content = t.NoiDung
            }).ToArray()
        });

        using var phanHoi = await client.SendAsync(yeuCau);
        var than = await phanHoi.Content.ReadAsStringAsync();
        if (!phanHoi.IsSuccessStatusCode)
            throw new LoiNghiepVu($"Dịch vụ AI trả lỗi {(int)phanHoi.StatusCode}: {than[..Math.Min(than.Length, 300)]}");

        using var doc = JsonDocument.Parse(than);
        return string.Concat(doc.RootElement.GetProperty("content").EnumerateArray()
            .Where(c => c.GetProperty("type").GetString() == "text")
            .Select(c => c.GetProperty("text").GetString()));
    }
}

/// <summary>Gọi Google Gemini GenerateContent API (hỗ trợ hội thoại đa lượt).</summary>
public class GeminiMoHinh : IMoHinhNgonNgu
{
    private readonly IHttpClientFactory _http;
    private readonly CauHinhAi _cauHinh;

    public GeminiMoHinh(IHttpClientFactory http, IOptions<CauHinhAi> cauHinh)
    {
        _http = http;
        _cauHinh = cauHinh.Value;
    }

    public async Task<string> Hoi(string huongDan, IReadOnlyList<TinNhanAi> hoiThoai)
    {
        var khoa = _cauHinh.ApiKey;
        if (string.IsNullOrWhiteSpace(khoa)) khoa = Environment.GetEnvironmentVariable("GEMINI_API_KEY");
        if (string.IsNullOrWhiteSpace(khoa))
            throw new LoiNghiepVu("Chưa cấu hình khóa API: điền Gemini:ApiKey trong appsettings.json hoặc đặt biến môi trường GEMINI_API_KEY.");

        var model = string.IsNullOrWhiteSpace(_cauHinh.Model) ? "gemini-2.5-flash" : _cauHinh.Model.Trim();
        var url = $"https://generativelanguage.googleapis.com/v1beta/models/{Uri.EscapeDataString(model)}:generateContent?key={Uri.EscapeDataString(khoa)}";

        var client = _http.CreateClient("Gemini");
        client.Timeout = TimeSpan.FromSeconds(60);
        using var yeuCau = new HttpRequestMessage(HttpMethod.Post, url);
        yeuCau.Content = JsonContent.Create(new
        {
            system_instruction = new { parts = new[] { new { text = huongDan } } },
            contents = hoiThoai.Select(t => new
            {
                role = t.VaiTro == "model" ? "model" : "user",
                parts = new[] { new { text = t.NoiDung } }
            }).ToArray(),
            generationConfig = new { maxOutputTokens = 1500 }
        });

        using var phanHoi = await client.SendAsync(yeuCau);
        var than = await phanHoi.Content.ReadAsStringAsync();
        if (!phanHoi.IsSuccessStatusCode)
            throw new LoiNghiepVu($"Dịch vụ AI trả lỗi {(int)phanHoi.StatusCode}: {than[..Math.Min(than.Length, 300)]}");

        using var doc = JsonDocument.Parse(than);
        if (!doc.RootElement.TryGetProperty("candidates", out var candidates) || candidates.GetArrayLength() == 0)
            return "";
        var content = candidates[0].GetProperty("content");
        if (!content.TryGetProperty("parts", out var parts))
            return "";
        return string.Concat(parts.EnumerateArray()
            .Where(p => p.TryGetProperty("text", out _))
            .Select(p => p.GetProperty("text").GetString()));
    }
}

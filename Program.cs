using System.Security.Cryptography.X509Certificates;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using VaxStock.Data;
using VaxStock.Models;
using VaxStock.Repositories;
using VaxStock.Services;
using VaxStock.Services.TroLyAi;

var builder = WebApplication.CreateBuilder(args);

// ---------------- Controller + JSON
builder.Services.AddControllers(o =>
    {
        // Thuộc tính string không có dấu ? không bị coi là bắt buộc (việc kiểm tra do Model/Service đảm nhận)
        o.SuppressImplicitRequiredAttributeForNonNullableReferenceTypes = true;
    })
    // Giữ nguyên tên thuộc tính khi trả JSON (MaPN, TenVX, ...) để khớp giao diện
    .AddJsonOptions(o => o.JsonSerializerOptions.PropertyNamingPolicy = null);

// Dữ liệu gửi lên sai kiểu -> 400 { loi } giống các lỗi nghiệp vụ khác
builder.Services.Configure<ApiBehaviorOptions>(o => o.InvalidModelStateResponseFactory = ctx =>
{
    var loi = ctx.ModelState.Values.SelectMany(v => v.Errors).Select(e => e.ErrorMessage)
                 .FirstOrDefault(m => !string.IsNullOrWhiteSpace(m)) ?? "Dữ liệu gửi lên không hợp lệ.";
    return new BadRequestObjectResult(new { loi = "Dữ liệu gửi lên không hợp lệ: " + loi });
});

// ---------------- Cấu hình
builder.Services.Configure<CauHinhCanhBao>(builder.Configuration.GetSection("CanhBao"));
builder.Services.Configure<CauHinhAi>(builder.Configuration.GetSection("Gemini"));

// ---------------- Tầng dữ liệu (Repository)
builder.Services.AddSingleton<IKetNoiCsdl, KetNoiSqlServer>();
builder.Services.AddScoped<ITaiKhoanRepository, TaiKhoanRepository>();
builder.Services.AddScoped<IDanhMucRepository, DanhMucRepository>();
builder.Services.AddScoped<ILoVacXinRepository, LoVacXinRepository>();
builder.Services.AddScoped<IChungTuRepository<PhieuNhap>, PhieuNhapRepository>();
builder.Services.AddScoped<IChungTuRepository<PhieuXuat>, PhieuXuatRepository>();
builder.Services.AddScoped<ITonKhoRepository, TonKhoRepository>();
builder.Services.AddScoped<ITongQuanRepository, TongQuanRepository>();
builder.Services.AddScoped<IBaoQuanRepository, BaoQuanRepository>();
builder.Services.AddScoped<IBaoCaoRepository, BaoCaoRepository>();
builder.Services.AddScoped<INhatKyRepository, NhatKyRepository>();
builder.Services.AddScoped<ITroLyAiRepository, TroLyAiRepository>();
builder.Services.AddScoped<IPhanTichAiRepository, PhanTichAiRepository>();

// ---------------- Tầng nghiệp vụ (Service)
builder.Services.AddSingleton<IBamMatKhau, BamMatKhauPbkdf2>();
builder.Services.AddScoped<ITaiKhoanService, TaiKhoanService>();
builder.Services.AddScoped<IDanhMucService, DanhMucService>();
builder.Services.AddScoped<ILoVacXinService, LoVacXinService>();
builder.Services.AddScoped<IChungTuService<PhieuNhap, DongPhieuNhap>, PhieuNhapService>();
builder.Services.AddScoped<IPhieuXuatService, PhieuXuatService>();
builder.Services.AddScoped<ITonKhoService, TonKhoService>();
builder.Services.AddScoped<ITongQuanService, TongQuanService>();
builder.Services.AddScoped<IBaoQuanService, BaoQuanService>();
builder.Services.AddScoped<IBaoCaoService, BaoCaoService>();
builder.Services.AddHttpClient("Gemini").ConfigurePrimaryHttpMessageHandler(() =>
{
    var handler = new SocketsHttpHandler();
    var caFile = Environment.GetEnvironmentVariable("SSL_CERT_FILE");
    if (!string.IsNullOrWhiteSpace(caFile) && File.Exists(caFile))
    {
        var extraRoots = new X509Certificate2Collection();
        extraRoots.ImportFromPemFile(caFile);
        handler.SslOptions.RemoteCertificateValidationCallback = (_, cert, chain, errors) =>
        {
            if (errors == System.Net.Security.SslPolicyErrors.None) return true;
            if (cert is null || chain is null) return false;
            using var customChain = new X509Chain();
            customChain.ChainPolicy.RevocationMode = X509RevocationMode.NoCheck;
            customChain.ChainPolicy.TrustMode = X509ChainTrustMode.CustomRootTrust;
            customChain.ChainPolicy.CustomTrustStore.AddRange(extraRoots);
            foreach (var el in chain.ChainElements)
                customChain.ChainPolicy.ExtraStore.Add(el.Certificate);
            return customChain.Build(new X509Certificate2(cert));
        };
    }
    return handler;
});
builder.Services.AddHttpClient();
builder.Services.AddSingleton<IBoKiemTraSql, BoKiemTraSql>();
builder.Services.AddScoped<IMoHinhNgonNgu, GeminiMoHinh>();
builder.Services.AddScoped<ITroLyAiService, TroLyAiService>();
builder.Services.AddScoped<IPhanTichAiService, PhanTichAiService>();

// ---------------- Đăng nhập bằng cookie; API trả 401/403 thay vì chuyển hướng
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(o =>
    {
        o.Cookie.Name = "vaxstock";
        o.ExpireTimeSpan = TimeSpan.FromHours(8);
        o.SlidingExpiration = true;
        o.Events.OnRedirectToLogin = ctx => { ctx.Response.StatusCode = 401; return Task.CompletedTask; };
        o.Events.OnRedirectToAccessDenied = ctx => { ctx.Response.StatusCode = 403; return Task.CompletedTask; };
    });
builder.Services.AddAuthorization();

var app = builder.Build();

// Lỗi nghiệp vụ (LoiNghiepVu) và lỗi từ CSDL (THROW trong thủ tục, trigger, ràng buộc) -> 400 { loi }
app.Use(async (ctx, next) =>
{
    try
    {
        await next();
    }
    catch (SqlException ex)
    {
        ctx.Response.StatusCode = 400;
        await ctx.Response.WriteAsJsonAsync(new { loi = ThongBaoLoiSql.Tao(ex) });
    }
    catch (LoiNghiepVu ex)
    {
        ctx.Response.StatusCode = 400;
        await ctx.Response.WriteAsJsonAsync(new { loi = ex.Message });
    }
});

app.UseDefaultFiles();
app.UseStaticFiles();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();

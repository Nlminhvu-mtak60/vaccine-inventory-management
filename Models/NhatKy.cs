namespace VaxStock.Models;

/// <summary>Một thao tác trong bảng NHATKYTHAOTAC.</summary>
public class NhatKyThaoTac
{
    public long MaNKTT { get; set; }
    public DateTime ThoiDiem { get; set; }
    public string HoTen { get; set; } = "";
    public string HanhDong { get; set; } = "";
    public string LoaiDoiTuong { get; set; } = "";
    public string MaDoiTuong { get; set; } = "";
    public string? NoiDungTruoc { get; set; }
    public string? NoiDungSau { get; set; }
    public string? LyDo { get; set; }
}

/// <summary>Kết quả trợ lý AI trả về giao diện.</summary>
public class KetQuaAi
{
    public string TraLoi { get; set; } = "";
    public string? Sql { get; set; }
    public List<string> Cot { get; set; } = new();
    public List<Dictionary<string, object?>> Dong { get; set; } = new();
}

/// <summary>Cấu hình mục "CanhBao" trong appsettings.json.</summary>
public class CauHinhCanhBao
{
    public int SoNgayTruocHan { get; set; } = 90;
}

/// <summary>Cấu hình mục "Anthropic" trong appsettings.json.</summary>
public class CauHinhAi
{
    public string? ApiKey { get; set; }
    public string Model { get; set; } = "claude-sonnet-5-5";
}

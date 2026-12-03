namespace VaxStock.Models;

/// <summary>Một lần đo nhiệt độ, độ ẩm (view v_NhietDo).</summary>
public class LanDoNhietDo
{
    public string MaNKBQ { get; set; } = "";
    public string MaKho { get; set; } = "";
    public string TenKho { get; set; } = "";
    public DateTime NgayDo { get; set; }
    public TimeSpan GioDo { get; set; }
    public string BuoiDo { get; set; } = "";
    public decimal NhietDo { get; set; }
    public decimal? DoAm { get; set; }
    public decimal? NhietDoMinApDung { get; set; }
    public decimal? NhietDoMaxApDung { get; set; }
    public decimal? DoAmMaxApDung { get; set; }
    public bool VuotNguong { get; set; }
    public bool DaXuLy { get; set; }
    public string? BienPhapXuLy { get; set; }
    public string? NguoiGhi { get; set; }
    public string? NguoiXuLy { get; set; }
    public string? GhiChu { get; set; }
}

/// <summary>Lần đo mới do người dùng nhập; tự kiểm tra dữ liệu của mình.</summary>
public class LanDoMoi
{
    public string MaKho { get; set; } = "";
    public DateTime NgayDo { get; set; }
    public string GioDo { get; set; } = "";
    public string BuoiDo { get; set; } = "";
    public decimal NhietDo { get; set; }
    public decimal? DoAm { get; set; }
    public string? GhiChu { get; set; }

    public TimeSpan LayGioDo()
    {
        if (!TimeSpan.TryParse(GioDo, out var gio)) throw new LoiNghiepVu("Giờ đo không hợp lệ (định dạng HH:mm).");
        return gio;
    }

    public void KiemTraHopLe()
    {
        if (string.IsNullOrWhiteSpace(MaKho)) throw new LoiNghiepVu("Phải chọn kho.");
        if (BuoiDo is not ("SANG" or "CHIEU" or "BO_SUNG")) throw new LoiNghiepVu("Buổi đo không hợp lệ.");
        if (DoAm is < 0 or > 100) throw new LoiNghiepVu("Độ ẩm phải từ 0 đến 100%.");
        if (NgayDo.Date > DateTime.Today) throw new LoiNghiepVu("Không ghi nhận lần đo ở ngày tương lai.");
        LayGioDo();
    }
}

/// <summary>Lần đo mới nhất của mỗi kho.</summary>
public class KhoMoiNhat
{
    public string MaKho { get; set; } = "";
    public string TenKho { get; set; } = "";
    public decimal? NhietDoMin { get; set; }
    public decimal? NhietDoMax { get; set; }
    public decimal? DoAmMax { get; set; }
    public DateTime? NgayDo { get; set; }
    public TimeSpan? GioDo { get; set; }
    public decimal? NhietDo { get; set; }
    public decimal? DoAm { get; set; }
    public bool? VuotNguong { get; set; }
}

public class NhietDoTheoNgay
{
    public DateTime NgayDo { get; set; }
    public decimal NhietDoTB { get; set; }
    public decimal CaoNhat { get; set; }
    public int CoVuot { get; set; }
}

public class TongHopBaoQuan
{
    public List<KhoMoiNhat> moiNhat { get; set; } = new();
    public List<LanDoNhietDo> nhatKy { get; set; } = new();
    public List<NhietDoTheoNgay> theoNgay { get; set; } = new();
}

/// <summary>Sổ theo dõi nhiệt độ, độ ẩm của một kho trong một tháng (in A4 ngang).</summary>
public class SoNhietDoThang
{
    public string MaKho { get; set; } = "";
    public string TenKho { get; set; } = "";
    public string? ViTri { get; set; }
    public string? LoaiKho { get; set; }
    public int Thang { get; set; }
    public int Nam { get; set; }
    public List<LanDoNhietDo> lanDo { get; set; } = new();
}

public class KetQuaLanDo
{
    public string MaNKBQ { get; set; } = "";
    public bool VuotNguong { get; set; }
}

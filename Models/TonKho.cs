using System.Text.Json.Serialization;

namespace VaxStock.Models;

/// <summary>Tồn của một lô tại một kho (view v_TonKhoLo) kèm đơn giá bình quân và tình trạng.</summary>
public class TonKhoLo
{
    public string MaKho { get; set; } = "";
    public string TenKho { get; set; } = "";
    public string MaVX { get; set; } = "";
    public string TenVX { get; set; } = "";
    public string DonViCoSo { get; set; } = "";
    public string MaLo { get; set; } = "";
    public string SoLo { get; set; } = "";
    public DateTime HanSuDung { get; set; }
    public int SoNgayConHan { get; set; }
    public string TrangThaiSuDung { get; set; } = "";
    public long TonLo { get; set; }
    public long TonDuDieuKien { get; set; }
    public decimal? DonGiaBinhQuan { get; set; }
    public decimal? GiaTri => DonGiaBinhQuan is null ? null : TonLo * DonGiaBinhQuan;

    /// <summary>DU_DIEU_KIEN, SAP_HET_HAN, HET_HAN hoặc KHOA (gán bởi XacDinhTinhTrang).</summary>
    public string TinhTrang { get; private set; } = "DU_DIEU_KIEN";
    /// <summary>Tên dùng ở màn hình Cảnh báo (cùng giá trị với TinhTrang).</summary>
    public string MucDo => TinhTrang;

    public void XacDinhTinhTrang(int soNgayCanhBao)
    {
        TinhTrang = TrangThaiSuDung == "KHOA" ? "KHOA"
                  : SoNgayConHan < 0 ? "HET_HAN"
                  : SoNgayConHan <= soNgayCanhBao ? "SAP_HET_HAN"
                  : "DU_DIEU_KIEN";
    }

    [JsonIgnore] public bool CanChuY => TinhTrang != "DU_DIEU_KIEN";
}

public class KetQuaTonKho
{
    public List<TonKhoLo> dong { get; set; } = new();
    public List<KhoVacXin> theoVacXin { get; set; } = new();
}

public class KetQuaCanhBao
{
    public List<TonKhoLo> lo { get; set; } = new();
    public List<KhoVacXin> tonThap { get; set; } = new();
    public List<LanDoNhietDo> nhietDo { get; set; } = new();
    public int soNgay { get; set; }
}

/// <summary>Một dòng thẻ kho (hàm fn_TheKho).</summary>
public class DongTheKho
{
    public DateTime ThoiDiem { get; set; }
    public string LoaiChungTu { get; set; } = "";
    public string MaChungTu { get; set; } = "";
    public int SoDong { get; set; }
    public string? DienGiai { get; set; }
    public string? SoLo { get; set; }
    public DateTime? HanSuDung { get; set; }
    public long Nhap { get; set; }
    public long Xuat { get; set; }
    public long TonSau { get; set; }
}

public class TheKho
{
    public long tonDau { get; set; }
    public List<DongTheKho> dong { get; set; } = new();
}

/* ---------------- Bảng điều khiển ---------------- */
public class SoLieuTongQuan
{
    public long TongTon { get; set; }
    public int SoKhoCoHang { get; set; }
    public int SoLoConTon { get; set; }
    public int SoLoaiVacXin { get; set; }
    public int LoSapHetHan { get; set; }
    public int LoKhongDuDieuKien { get; set; }
    public int DuoiToiThieu { get; set; }
    public int NhietDoChuaXuLy { get; set; }
    public int ChoGhiSo { get; set; }
}

public class NhapXuatNgay
{
    public DateTime Ngay { get; set; }
    public long Nhap { get; set; }
    public long Xuat { get; set; }
}

public class TonTheoKho
{
    public string TenKho { get; set; } = "";
    public long Ton { get; set; }
}

public class BangDieuKhien
{
    public SoLieuTongQuan tong { get; set; } = new();
    public List<NhapXuatNgay> bayNgay { get; set; } = new();
    public List<TonTheoKho> theoKho { get; set; } = new();
    public List<TonKhoLo> sapHetHan { get; set; } = new();
    public List<ChungTuTomTat> chungTu { get; set; } = new();
    public int soNgayCanhBao { get; set; }
}

/// <summary>Dữ liệu cho các ô chọn trên giao diện.</summary>
public class DuLieuChon
{
    public List<Kho> kho { get; set; } = new();
    public List<VacXin> vacxin { get; set; } = new();
    public List<NhaCungCap> ncc { get; set; } = new();
    public List<DonViNhan> dvn { get; set; } = new();
    public List<NhaSanXuat> nsx { get; set; } = new();
    public List<NhanVien> nv { get; set; } = new();
    public List<DonViQuyDoi> donvi { get; set; } = new();
    public List<LoVacXin> lo { get; set; } = new();
    public List<KhoVacXin> khovx { get; set; } = new();
}

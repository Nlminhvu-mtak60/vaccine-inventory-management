using System.Text.Json.Serialization;

namespace VaxStock.Models;

/* ==========================================================================
   CHỨNG TỪ KHO
   ChungTu (trừu tượng)
     └─ ChungTu<TDong> (trừu tượng, có danh sách dòng)
          ├─ PhieuNhap  (dòng: DongPhieuNhap)
          └─ PhieuXuat  (dòng: DongPhieuXuat)
   DongChungTu (trừu tượng)
     ├─ DongPhieuNhap
     └─ DongPhieuXuat
   ========================================================================== */

public static class TrangThaiChungTu
{
    public const string Nhap = "NHAP";
    public const string DaGhiSo = "DA_GHI_SO";
    public const string Huy = "HUY";
}

/// <summary>Phần chung của mọi dòng chứng từ: lô, kho, đơn vị, số lượng.</summary>
public abstract class DongChungTu
{
    public int SoDong { get; set; }
    public string MaLo { get; set; } = "";
    public string MaVX { get; set; } = "";
    public string MaDonVi { get; set; } = "";
    public string MaKho { get; set; } = "";
    public decimal SoLuong { get; set; }
    public decimal HeSoQuyDoi { get; set; }
    public long SoLuongCoSo { get; set; }
    public decimal? DonGia { get; set; }
    public decimal? ThanhTien { get; set; }
    public string? GhiChu { get; set; }

    // Thông tin hiển thị
    public string? SoLo { get; set; }
    public DateTime? HanSuDung { get; set; }
    public string? TenVX { get; set; }
    public string? TenDonVi { get; set; }
    public string? TenKho { get; set; }

    /// <summary>Kiểm tra dữ liệu người dùng nhập; lớp con bổ sung quy tắc riêng.</summary>
    public virtual void KiemTra(int soDong)
    {
        if (string.IsNullOrWhiteSpace(MaLo) || string.IsNullOrWhiteSpace(MaKho) || string.IsNullOrWhiteSpace(MaDonVi))
            throw new LoiNghiepVu($"Dòng {soDong}: phải chọn đủ kho, lô và đơn vị.");
        if (SoLuong <= 0) throw new LoiNghiepVu($"Dòng {soDong}: số lượng phải lớn hơn 0.");
    }

    /// <summary>Gắn thông tin lấy từ CSDL: vắc xin của lô, hệ số và lượng cơ sở.</summary>
    public virtual void HoanThien(int soDong, LoVacXin lo, DonViQuyDoi donVi)
    {
        SoDong = soDong;
        MaVX = lo.MaVX;
        SoLo = lo.SoLo;
        HeSoQuyDoi = donVi.HeSoQuyDoi;
        SoLuongCoSo = donVi.QuyDoiRaCoSo(SoLuong);
    }
}

public class DongPhieuNhap : DongChungTu
{
    /// <summary>Kết quả kiểm nhập (QT.KD.15): DAT hoặc NGHI_NGO. Lô nghi ngờ tự vào biệt trữ khi ghi sổ.</summary>
    public string KetQuaKiemNhap { get; set; } = "DAT";

    [JsonIgnore] public bool NghiNgo => KetQuaKiemNhap == "NGHI_NGO";

    public override void KiemTra(int soDong)
    {
        base.KiemTra(soDong);
        if (DonGia is < 0) throw new LoiNghiepVu($"Dòng {soDong}: đơn giá nhập không hợp lệ.");
        if (KetQuaKiemNhap is not ("DAT" or "NGHI_NGO"))
            throw new LoiNghiepVu($"Dòng {soDong}: kết quả kiểm nhập không hợp lệ.");
        if (NghiNgo && string.IsNullOrWhiteSpace(GhiChu))
            throw new LoiNghiepVu($"Dòng {soDong}: dòng nghi ngờ phải ghi rõ hiện tượng ở cột ghi chú.");
    }

    /// <summary>Giá tạm tính khi hoàn trả; thủ tục ghi sổ tính lại theo giá đã cấp phát.</summary>
    public void GanGiaTamTinh(decimal donGiaCoSo) => DonGia = Math.Round(donGiaCoSo * HeSoQuyDoi, 2);
}

public class DongPhieuXuat : DongChungTu
{
    public string? LyDoChonLo { get; set; }

    /// <summary>Gán giá tạm tính theo giá bình quân hiện tại của lô; thủ tục ghi sổ sẽ tính lại.</summary>
    public void GanGiaTamTinh(decimal donGiaCoSo) => DonGia = Math.Round(donGiaCoSo * HeSoQuyDoi, 4);
}

/// <summary>Phần chung của phiếu nhập và phiếu xuất.</summary>
public abstract class ChungTu
{
    public DateTime NgayLap { get; set; } = DateTime.Today;
    public string TrangThai { get; set; } = TrangThaiChungTu.Nhap;
    public DateTime? ThoiDiemGhiSo { get; set; }
    public string MaNVLap { get; set; } = "";
    public string? NguoiLap { get; set; }
    public string? NguoiXacNhan { get; set; }
    // Người ký trên phiếu theo mẫu 01-VT / 02-VT (chọn khi lập phiếu nháp)
    public string? MaNVThuKho { get; set; }
    public string? MaNVKeToan { get; set; }
    public string? MaNVLanhDao { get; set; }
    public string? ThuKho { get; set; }
    public string? KeToan { get; set; }
    public string? LanhDao { get; set; }
    public string? GhiChu { get; set; }
    public decimal TongTien { get; set; }

    /// <summary>Mã phiếu (MaPN hoặc MaPX tùy lớp con).</summary>
    [JsonIgnore] public abstract string? MaPhieu { get; }
    public abstract void GanMa(string? ma);
    [JsonIgnore] public abstract IEnumerable<DongChungTu> CacDong { get; }

    [JsonIgnore] public bool LaNhap => TrangThai == TrangThaiChungTu.Nhap;

    /// <summary>Kiểm tra toàn phiếu trước khi lưu (mẫu chung, lớp con bổ sung bằng KiemTraRieng).</summary>
    public void KiemTraHopLe()
    {
        if (!CacDong.Any()) throw new LoiNghiepVu("Phiếu phải có ít nhất một dòng.");
        var i = 0;
        foreach (var d in CacDong) d.KiemTra(++i);
        KiemTraRieng();
    }

    protected abstract void KiemTraRieng();

    public decimal TinhTongTien() => CacDong.Sum(d => d.SoLuong * (d.DonGia ?? 0));
}

/// <summary>Chứng từ có danh sách dòng kiểu TDong.</summary>
public abstract class ChungTu<TDong> : ChungTu where TDong : DongChungTu
{
    public List<TDong> Dong { get; set; } = new();
    [JsonIgnore] public override IEnumerable<DongChungTu> CacDong => Dong;
}

public class PhieuNhap : ChungTu<DongPhieuNhap>
{
    public string? MaPN { get; set; }
    public string LoaiNhap { get; set; } = "NHAP_NGOAI";
    public string? MaNCC { get; set; }
    public string? TenNCC { get; set; }
    public string? MaDVN { get; set; }       // đơn vị trả lại (phiếu hoàn trả)
    public string? TenDVN { get; set; }
    public DateTime? NgayTiepNhan { get; set; }
    public string? SoChungTuGiao { get; set; }
    public string? NguoiGiao { get; set; }
    public string? LyDoNhap { get; set; }
    public string? LyDoHuy { get; set; }
    public DateTime? ThoiDiemHuy { get; set; }

    [JsonIgnore] public override string? MaPhieu => MaPN;
    public override void GanMa(string? ma) => MaPN = ma;
    [JsonIgnore] public bool LaHoanTra => LoaiNhap == "HOAN_TRA";

    protected override void KiemTraRieng()
    {
        switch (LoaiNhap)
        {
            case "NHAP_NGOAI":
                if (string.IsNullOrWhiteSpace(MaNCC)) throw new LoiNghiepVu("Phiếu nhập từ nhà cung cấp phải chọn nhà cung cấp.");
                MaDVN = null;
                break;
            case "KHOI_TAO":                                  // tồn đầu: lập theo chứng từ giấy đã kiểm tra
                MaNCC = null; MaDVN = null;
                break;
            case "HOAN_TRA":                                  // QT.KD.02: phòng tiêm trả lại hàng chưa dùng
                if (string.IsNullOrWhiteSpace(MaDVN)) throw new LoiNghiepVu("Phiếu hoàn trả phải chọn đơn vị trả.");
                MaNCC = null;
                break;
            default:
                throw new LoiNghiepVu("Loại nhập không hợp lệ.");
        }
        if (!LaHoanTra && Dong.Any(d => d.DonGia is null))
            throw new LoiNghiepVu("Phải nhập đơn giá cho tất cả các dòng.");
        if (NgayTiepNhan is not null && NgayTiepNhan.Value.Date < NgayLap.Date.AddYears(-1))
            throw new LoiNghiepVu("Ngày tiếp nhận không hợp lệ.");
    }
}

public class PhieuXuat : ChungTu<DongPhieuXuat>
{
    public string? MaPX { get; set; }
    public string LoaiXuat { get; set; } = "CAP_PHAT";
    public string? MaDVN { get; set; }
    public string? TenDVN { get; set; }
    public string? MaNCC { get; set; }       // nhà cung cấp nhận lại hàng (phiếu trả nhà cung cấp)
    public string? TenNCC { get; set; }
    public string? NguoiNhan { get; set; }
    public string? LyDoXuat { get; set; }
    public string? SoQuyetDinhHuy { get; set; }
    public string? LyDoHuyPhieu { get; set; }
    public DateTime? ThoiDiemHuyPhieu { get; set; }

    [JsonIgnore] public override string? MaPhieu => MaPX;
    public override void GanMa(string? ma) => MaPX = ma;

    protected override void KiemTraRieng()
    {
        switch (LoaiXuat)
        {
            case "CAP_PHAT":
                if (string.IsNullOrWhiteSpace(MaDVN)) throw new LoiNghiepVu("Phiếu cấp phát phải chọn đơn vị nhận.");
                SoQuyetDinhHuy = null; MaNCC = null;
                break;
            case "HUY_HANG":                                  // QT.KD.04: hủy theo quyết định
                if (string.IsNullOrWhiteSpace(SoQuyetDinhHuy)) throw new LoiNghiepVu("Phiếu xuất hủy phải có số quyết định hủy.");
                MaDVN = null; MaNCC = null;
                break;
            case "TRA_NCC":                                   // QT.KD.01: hàng không đạt, thu hồi trả nhà cung cấp
                if (string.IsNullOrWhiteSpace(MaNCC)) throw new LoiNghiepVu("Phiếu trả nhà cung cấp phải chọn nhà cung cấp.");
                MaDVN = null; SoQuyetDinhHuy = null;
                break;
            default:
                throw new LoiNghiepVu("Loại xuất không hợp lệ.");
        }
    }
}

/// <summary>Một dòng trong danh sách chứng từ (view v_ChungTu).</summary>
public class ChungTuTomTat
{
    public string Huong { get; set; } = "";
    public string MaPhieu { get; set; } = "";
    public string Loai { get; set; } = "";
    public DateTime NgayLap { get; set; }
    public DateTime? ThoiDiemGhiSo { get; set; }
    public string TrangThai { get; set; } = "";
    public string DoiTac { get; set; } = "";
    public string MaNVLap { get; set; } = "";
    public string NguoiLap { get; set; } = "";
    public string? NguoiXacNhan { get; set; }
    public decimal TongTien { get; set; }
    public string? LyDoHuy { get; set; }
    public DateTime? ThoiDiemHuy { get; set; }
}

/// <summary>Kết quả trả về khi xem một phiếu: phần đầu và các dòng.</summary>
public class ChiTietPhieu<TPhieu, TDong>
{
    public TPhieu phieu { get; set; } = default!;
    public List<TDong> dong { get; set; } = new();
}

/// <summary>Một lô được thủ tục sp_DeXuatFEFO đề xuất.</summary>
public class DeXuatLo
{
    public string MaLo { get; set; } = "";
    public string SoLo { get; set; } = "";
    public DateTime HanSuDung { get; set; }
    public long TonTaiKho { get; set; }
    public long LuongDeXuat { get; set; }
    public decimal? DonGiaCoSoDuKien { get; set; }
}

using VaxStock.Models;

namespace VaxStock.Repositories;

/* Các interface của tầng truy cập dữ liệu.
   Service và Controller chỉ làm việc với interface, không biết bên dưới là SQL Server + Dapper. */

public interface ITaiKhoanRepository
{
    Task<TaiKhoan?> LayTheoTen(string tenDangNhap);
    Task CapNhatLanDangNhap(string tenDangNhap);
    Task DoiMatKhau(string tenDangNhap, string matKhauHash);
}

public interface IDanhMucRepository
{
    Task<List<VacXin>> LayVacXin();
    Task<List<NhaSanXuat>> LayNhaSanXuat();
    Task<List<NhaCungCap>> LayNhaCungCap();
    Task<List<Kho>> LayKho();
    Task<List<DonViNhan>> LayDonViNhan();
    Task<List<NhanVien>> LayNhanVien();
    Task Them(DoiTuongDanhMuc doiTuong, string maNV);
    Task CapNhat(string loai, string ma, string ten, bool dangSuDung, string maNV);

    Task<List<DonViQuyDoiChiTiet>> LayDonViQuyDoi();
    Task<DonViQuyDoi?> LayDonVi(string maVX, string maDonVi);
    Task ThemDonVi(DonViQuyDoi donVi);
    Task DoiTrangThaiDonVi(string maVX, string maDonVi);
    Task PhanCongVacXinChoKho(PhanCongYeuCau yc, string maNV);
    Task CapNhatMucTon(PhanCongYeuCau yc, string maNV);
}

public interface ILoVacXinRepository
{
    Task<List<LoVacXin>> LayTatCa();
    Task<LoVacXin?> LayTheoMa(string maLo);
    Task<ChiTietLo> LayChiTiet(string maLo);
    Task<decimal?> DonGiaBinhQuan(string maLo);
    Task<string> Them(LoVacXin lo, string maNV);
    Task KhoaMo(string maLo, bool khoa, string? lyDo, string maNV);
}

/// <summary>Thao tác chung của phiếu nhập và phiếu xuất (generic theo loại phiếu).</summary>
public interface IChungTuRepository<TPhieu> where TPhieu : ChungTu
{
    Task<TPhieu?> LayTheoMa(string ma);
    Task<string> Luu(TPhieu phieu, string maNV);
    Task GhiSo(string ma, string maNVXacNhan);
    Task Huy(string ma, string maNV, string lyDo);
}

public interface ITonKhoRepository
{
    Task<List<TonKhoLo>> LayTonTheoLo(string? maKho, string? maVX);
    Task<List<KhoVacXin>> LayTonTheoVacXin(string? maKho, string? maVX);
    Task<List<KhoVacXin>> LayKhoVacXin();
    Task<bool> DaPhanCong(string maKho, string maVX);
    Task<List<DeXuatLo>> DeXuatFefo(string maKho, string maVX, long soLuong);
    Task<TheKho> LayTheKho(string maKho, string maVX, DateTime tu, DateTime den);
}

public interface ITongQuanRepository
{
    Task<BangDieuKhien> LayBangDieuKhien(int soNgayCanhBao);
    Task<List<ChungTuTomTat>> LayDanhSachChungTu(string? huong, string? trangThai, string? loai);
}

public interface IBaoQuanRepository
{
    Task<TongHopBaoQuan> TongHop(string? maKho);
    Task<SoNhietDoThang?> LaySoThang(string maKho, int thang, int nam);
    Task<List<LanDoNhietDo>> LayVuotNguongChuaXuLy();
    Task<KetQuaLanDo> Them(LanDoMoi lanDo, string maNV);
    Task<bool> GhiXuLy(string maNKBQ, string bienPhap, string maNV);
}

public interface IBaoCaoRepository
{
    Task<List<DongNhapXuatTon>> NhapXuatTon(DateTime tu, DateTime den, string? maKho);
    Task<ThongKeCapPhat> LayThongKeCapPhat(int thang, int nam);
    Task<BaoCaoGiaTri> GiaTriTon();
}

public interface INhatKyRepository
{
    Task<List<NhatKyThaoTac>> LayThaoTac(string? hanhDong, string? ngay, string? tuKhoa);
}

public interface ITroLyAiRepository
{
    /// <summary>Chạy câu SELECT dưới quyền người dùng chỉ đọc app_ai.</summary>
    Task<(List<string> cot, List<Dictionary<string, object?>> dong)> ChayChiDoc(string sql, int toiDa);
    Task GhiNhatKy(string tenDangNhap, string cauHoi, string? sql, int? soDong, string? loi);
}

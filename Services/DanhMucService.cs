using VaxStock.Models;
using VaxStock.Repositories;

namespace VaxStock.Services;

public interface IDanhMucService
{
    Task<DuLieuChon> LayDuLieuChon();
    Task<List<DanhMucMuc>> LayDanhMuc();
    Task Them(DanhMucYeuCau yc, NguoiDungHienTai nguoiDung);
    Task CapNhat(string loai, string ma, SuaDanhMucYeuCau yc, NguoiDungHienTai nguoiDung);
    Task<List<DonViQuyDoiChiTiet>> LayDonViQuyDoi();
    Task ThemDonVi(DonViQuyDoi donVi, NguoiDungHienTai nguoiDung);
    Task DoiTrangThaiDonVi(string maVX, string maDonVi, NguoiDungHienTai nguoiDung);
    Task PhanCong(PhanCongYeuCau yc, NguoiDungHienTai nguoiDung);
    Task CapNhatMucTon(PhanCongYeuCau yc, NguoiDungHienTai nguoiDung);
}

public class DanhMucService : IDanhMucService
{
    private readonly IDanhMucRepository _danhMuc;
    private readonly ILoVacXinRepository _lo;
    private readonly ITonKhoRepository _tonKho;

    public DanhMucService(IDanhMucRepository danhMuc, ILoVacXinRepository lo, ITonKhoRepository tonKho)
    {
        _danhMuc = danhMuc;
        _lo = lo;
        _tonKho = tonKho;
    }

    /// <summary>Dữ liệu cho các ô chọn: chỉ lấy danh mục đang sử dụng (trừ kho và vắc xin, giao diện tự lọc).</summary>
    public async Task<DuLieuChon> LayDuLieuChon() => new()
    {
        kho = await _danhMuc.LayKho(),
        vacxin = await _danhMuc.LayVacXin(),
        ncc = (await _danhMuc.LayNhaCungCap()).Where(x => x.DangSuDung).OrderBy(x => x.TenNCC).ToList(),
        dvn = (await _danhMuc.LayDonViNhan()).Where(x => x.DangSuDung).OrderBy(x => x.TenDVN).ToList(),
        nsx = (await _danhMuc.LayNhaSanXuat()).Where(x => x.DangSuDung).OrderBy(x => x.TenNSX).ToList(),
        nv = (await _danhMuc.LayNhanVien()).Where(x => x.DangSuDung).ToList(),
        donvi = (await _danhMuc.LayDonViQuyDoi()).Where(x => x.TrangThaiHoatDong)
                    .OrderBy(x => x.MaVX).ThenBy(x => x.HeSoQuyDoi).Cast<DonViQuyDoi>().ToList(),
        lo = (await _lo.LayTatCa()).OrderBy(x => x.TenVX).ThenBy(x => x.HanSuDung).ToList(),
        khovx = await _tonKho.LayKhoVacXin()
    };

    /// <summary>
    /// Gộp 6 loại danh mục vào một danh sách. Đây là chỗ dùng đa hình:
    /// mỗi đối tượng tự biết Ma, Ten, MoTa của mình qua ChuyenThanhMuc().
    /// </summary>
    public async Task<List<DanhMucMuc>> LayDanhMuc()
    {
        var tatCa = new List<DoiTuongDanhMuc>();
        tatCa.AddRange(await _danhMuc.LayVacXin());
        tatCa.AddRange(await _danhMuc.LayNhaSanXuat());
        tatCa.AddRange(await _danhMuc.LayNhaCungCap());
        tatCa.AddRange(await _danhMuc.LayKho());
        tatCa.AddRange(await _danhMuc.LayDonViNhan());
        tatCa.AddRange(await _danhMuc.LayNhanVien());
        return tatCa.Select(x => x.ChuyenThanhMuc())
                    .OrderBy(x => x.Loai, StringComparer.Ordinal).ThenBy(x => x.Ma, StringComparer.Ordinal)
                    .ToList();
    }

    public async Task Them(DanhMucYeuCau yc, NguoiDungHienTai nguoiDung)
    {
        nguoiDung.YeuCauQuyenQuanLy();
        var doiTuong = TaoDoiTuong(yc);
        doiTuong.KiemTraHopLe();          // gọi phiên bản KiemTraHopLe của đúng lớp con
        await _danhMuc.Them(doiTuong, nguoiDung.MaNV);
    }

    public async Task CapNhat(string loai, string ma, SuaDanhMucYeuCau yc, NguoiDungHienTai nguoiDung)
    {
        nguoiDung.YeuCauQuyenQuanLy();
        if (string.IsNullOrWhiteSpace(yc.Ten)) throw new LoiNghiepVu("Phải nhập tên.");
        await _danhMuc.CapNhat(loai, ma, yc.Ten.Trim(), yc.DangSuDung, nguoiDung.MaNV);
    }

    /// <summary>Factory: từ form chung tạo đúng đối tượng con theo Loai.</summary>
    private static DoiTuongDanhMuc TaoDoiTuong(DanhMucYeuCau r)
    {
        var ma = r.Ma?.Trim() ?? "";
        var ten = r.Ten?.Trim() ?? "";
        return r.Loai switch
        {
            "VX" => new VacXin
            {
                MaVX = ma, TenVX = ten, PhongBenh = r.PhongBenh, DonViCoSo = r.DonViCoSo ?? "",
                NhietDoBaoQuanMin = r.NhietDoMin, NhietDoBaoQuanMax = r.NhietDoMax, MaNSX = r.MaNSX ?? "",
                MaDonViCoSo = r.MaDonViCoSo
            },
            "NSX" => new NhaSanXuat
            {
                MaNSX = ma, TenNSX = ten, QuocGia = string.IsNullOrWhiteSpace(r.QuocGia) ? "Việt Nam" : r.QuocGia,
                DiaChi = r.DiaChi, DienThoai = r.DienThoai
            },
            "NCC" => new NhaCungCap
            {
                MaNCC = ma, TenNCC = ten, MaSoThue = string.IsNullOrWhiteSpace(r.MaSoThue) ? null : r.MaSoThue,
                DiaChi = r.DiaChi ?? "", DienThoai = r.DienThoai, NguoiLienHe = r.NguoiLienHe
            },
            "KHO" => new Kho
            {
                MaKho = ma, TenKho = ten, ViTri = r.DiaChi, LoaiKho = r.LoaiKho ?? "KHO_LANH",
                NhietDoMin = r.NhietDoMin, NhietDoMax = r.NhietDoMax, DoAmMax = r.DoAmMax
            },
            "DVN" => new DonViNhan
            {
                MaDVN = ma, TenDVN = ten, LoaiDonVi = r.LoaiDonVi, DiaChi = r.DiaChi,
                NguoiLienHe = r.NguoiLienHe, DienThoai = r.DienThoai
            },
            "NV" => new NhanVien
            {
                MaNV = ma, HoTen = ten, ChucVu = r.ChucVu, DienThoai = r.DienThoai, DuocXacNhan = r.DuocXacNhan == true
            },
            _ => throw new LoiNghiepVu("Loại danh mục không hợp lệ.")
        };
    }

    // ---------------- Đơn vị quy đổi
    public Task<List<DonViQuyDoiChiTiet>> LayDonViQuyDoi() => _danhMuc.LayDonViQuyDoi();

    public async Task ThemDonVi(DonViQuyDoi donVi, NguoiDungHienTai nguoiDung)
    {
        nguoiDung.YeuCauQuyenQuanLy();
        donVi.KiemTraHopLe();
        await _danhMuc.ThemDonVi(donVi);
    }

    public async Task DoiTrangThaiDonVi(string maVX, string maDonVi, NguoiDungHienTai nguoiDung)
    {
        nguoiDung.YeuCauQuyenQuanLy();
        await _danhMuc.DoiTrangThaiDonVi(maVX, maDonVi);
    }

    // ---------------- Phân công vắc xin cho kho
    public async Task PhanCong(PhanCongYeuCau yc, NguoiDungHienTai nguoiDung)
    {
        nguoiDung.YeuCauQuyenQuanLy();
        if (string.IsNullOrWhiteSpace(yc.MaKho) || string.IsNullOrWhiteSpace(yc.MaVX))
            throw new LoiNghiepVu("Phải chọn kho và vắc xin.");
        if (yc.MucTonToiThieu < 0) throw new LoiNghiepVu("Mức tồn tối thiểu không được âm.");
        if (yc.MucTonToiDa < yc.MucTonToiThieu)
            throw new LoiNghiepVu("Mức tồn tối đa phải lớn hơn hoặc bằng mức tồn tối thiểu.");
        await _danhMuc.PhanCongVacXinChoKho(yc, nguoiDung.MaNV);
    }

    // ---------------- Sửa mức tồn của cặp kho – vắc xin đã phân công
    public async Task CapNhatMucTon(PhanCongYeuCau yc, NguoiDungHienTai nguoiDung)
    {
        nguoiDung.YeuCauQuyenQuanLy();
        if (yc.MucTonToiThieu < 0) throw new LoiNghiepVu("Mức tồn tối thiểu không được âm.");
        if (yc.MucTonToiDa < yc.MucTonToiThieu)
            throw new LoiNghiepVu("Mức tồn tối đa phải lớn hơn hoặc bằng mức tồn tối thiểu.");
        await _danhMuc.CapNhatMucTon(yc, nguoiDung.MaNV);
    }
}

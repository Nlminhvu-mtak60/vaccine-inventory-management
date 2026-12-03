using System.Data;
using Dapper;
using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public class DanhMucRepository : RepositoryBase, IDanhMucRepository
{
    // Bảng, cột mã, cột tên, cột trạng thái của từng loại danh mục
    private static readonly Dictionary<string, (string Bang, string CotMa, string CotTen, string CotTrangThai)> BangDanhMuc = new()
    {
        ["VX"] = ("VACXIN", "MaVX", "TenVX", "TrangThaiHoatDong"),
        ["NSX"] = ("NHASANXUAT", "MaNSX", "TenNSX", "TrangThaiHoatDong"),
        ["NCC"] = ("NHACUNGCAP", "MaNCC", "TenNCC", "TrangThaiHoatDong"),
        ["KHO"] = ("KHO", "MaKho", "TenKho", "TrangThaiKho"),
        ["DVN"] = ("DONVINHAN", "MaDVN", "TenDVN", "TrangThaiHoatDong"),
        ["NV"] = ("NHANVIEN", "MaNV", "HoTen", "TrangThaiHoatDong"),
    };

    public DanhMucRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public Task<List<VacXin>> LayVacXin() => DocDanhSach<VacXin>(@"
        SELECT MaVX, TenVX, SoDangKy, PhongBenh, DonViCoSo, NhietDoBaoQuanMin, NhietDoBaoQuanMax, MaNSX, TrangThaiHoatDong
        FROM VACXIN ORDER BY TenVX");

    public Task<List<NhaSanXuat>> LayNhaSanXuat() => DocDanhSach<NhaSanXuat>(
        "SELECT MaNSX, TenNSX, QuocGia, DiaChi, DienThoai, TrangThaiHoatDong FROM NHASANXUAT ORDER BY MaNSX");

    public Task<List<NhaCungCap>> LayNhaCungCap() => DocDanhSach<NhaCungCap>(
        "SELECT MaNCC, TenNCC, MaSoThue, DiaChi, DienThoai, NguoiLienHe, TrangThaiHoatDong FROM NHACUNGCAP ORDER BY MaNCC");

    public Task<List<Kho>> LayKho() => DocDanhSach<Kho>(
        "SELECT MaKho, TenKho, ViTri, LoaiKho, NhietDoMin, NhietDoMax, DoAmMax, TrangThaiKho FROM KHO ORDER BY MaKho");

    public Task<List<DonViNhan>> LayDonViNhan() => DocDanhSach<DonViNhan>(
        "SELECT MaDVN, TenDVN, LoaiDonVi, DiaChi, NguoiLienHe, DienThoai, TrangThaiHoatDong FROM DONVINHAN ORDER BY MaDVN");

    public Task<List<NhanVien>> LayNhanVien() => DocDanhSach<NhanVien>(
        "SELECT MaNV, HoTen, ChucVu, DienThoai, DuocXacNhan, TrangThaiHoatDong FROM NHANVIEN ORDER BY MaNV");

    /// <summary>Thêm mới: chọn câu lệnh theo kiểu thực tế của đối tượng (pattern matching).</summary>
    public Task Them(DoiTuongDanhMuc doiTuong, string maNV) => TrongGiaoDich(async (con, tx) =>
    {
        switch (doiTuong)
        {
            case VacXin vx:
                await con.ExecuteAsync(@"
                    INSERT INTO VACXIN (MaVX, TenVX, PhongBenh, DonViCoSo, NhietDoBaoQuanMin, NhietDoBaoQuanMax, MaNSX)
                    VALUES (@MaVX, @TenVX, @PhongBenh, @DonViCoSo, @NhietDoBaoQuanMin, @NhietDoBaoQuanMax, @MaNSX)", vx, tx);
                // Đơn vị cơ sở luôn có hệ số 1
                await con.ExecuteAsync(@"
                    INSERT INTO DONVIQUYDOI (MaVX, MaDonVi, TenDonVi, HeSoQuyDoi) VALUES (@MaVX, @MaDonVi, @DonViCoSo, 1)",
                    new { vx.MaVX, MaDonVi = string.IsNullOrWhiteSpace(vx.MaDonViCoSo) ? "CS" : vx.MaDonViCoSo, vx.DonViCoSo }, tx);
                break;
            case NhaSanXuat nsx:
                await con.ExecuteAsync(@"INSERT INTO NHASANXUAT (MaNSX, TenNSX, QuocGia, DiaChi, DienThoai)
                                         VALUES (@MaNSX, @TenNSX, @QuocGia, @DiaChi, @DienThoai)", nsx, tx);
                break;
            case NhaCungCap ncc:
                await con.ExecuteAsync(@"INSERT INTO NHACUNGCAP (MaNCC, TenNCC, MaSoThue, DiaChi, DienThoai, NguoiLienHe)
                                         VALUES (@MaNCC, @TenNCC, @MaSoThue, @DiaChi, @DienThoai, @NguoiLienHe)", ncc, tx);
                break;
            case Kho kho:
                await con.ExecuteAsync(@"INSERT INTO KHO (MaKho, TenKho, ViTri, LoaiKho, NhietDoMin, NhietDoMax, DoAmMax)
                                         VALUES (@MaKho, @TenKho, @ViTri, @LoaiKho, @NhietDoMin, @NhietDoMax, @DoAmMax)", kho, tx);
                break;
            case DonViNhan dvn:
                await con.ExecuteAsync(@"INSERT INTO DONVINHAN (MaDVN, TenDVN, LoaiDonVi, DiaChi, NguoiLienHe, DienThoai)
                                         VALUES (@MaDVN, @TenDVN, @LoaiDonVi, @DiaChi, @NguoiLienHe, @DienThoai)", dvn, tx);
                break;
            case NhanVien nv:
                await con.ExecuteAsync(@"INSERT INTO NHANVIEN (MaNV, HoTen, ChucVu, DienThoai, DuocXacNhan)
                                         VALUES (@MaNV, @HoTen, @ChucVu, @DienThoai, @DuocXacNhan)", nv, tx);
                break;
            default:
                throw new LoiNghiepVu("Loại danh mục không hợp lệ.");
        }
        var bang = BangDanhMuc[doiTuong.LoaiDanhMuc].Bang;
        await GhiNhatKy(con, tx, maNV, "THEM", bang, doiTuong.Ma, null, doiTuong.Ten);
        return 0;
    });

    public Task CapNhat(string loai, string ma, string ten, bool dangSuDung, string maNV) => TrongGiaoDich(async (con, tx) =>
    {
        if (!BangDanhMuc.TryGetValue(loai, out var b)) throw new LoiNghiepVu("Loại danh mục không hợp lệ.");
        object trangThai = loai == "KHO" ? (object)(dangSuDung ? "HOAT_DONG" : "NGUNG_SU_DUNG") : (dangSuDung ? 1 : 0);
        var n = await con.ExecuteAsync(
            $"UPDATE {b.Bang} SET {b.CotTen} = @ten, {b.CotTrangThai} = @trangThai WHERE {b.CotMa} = @ma",
            new { ten, trangThai, ma }, tx);
        if (n == 0) throw new LoiNghiepVu("Không tìm thấy danh mục.");
        await GhiNhatKy(con, tx, maNV, "SUA", b.Bang, ma, null, $"{ten} – {(dangSuDung ? "Đang sử dụng" : "Ngừng sử dụng")}");
        return 0;
    });

    // ---------------- Đơn vị quy đổi
    public Task<List<DonViQuyDoiChiTiet>> LayDonViQuyDoi() => DocDanhSach<DonViQuyDoiChiTiet>(@"
        SELECT d.MaVX, v.TenVX, v.DonViCoSo, d.MaDonVi, d.TenDonVi, d.HeSoQuyDoi, d.TrangThaiHoatDong,
               CASE WHEN EXISTS (SELECT 1 FROM CHITIETPHIEUNHAP c WHERE c.MaVX = d.MaVX AND c.MaDonVi = d.MaDonVi)
                      OR EXISTS (SELECT 1 FROM CHITIETPHIEUXUAT c WHERE c.MaVX = d.MaVX AND c.MaDonVi = d.MaDonVi)
                    THEN 1 ELSE 0 END AS DaDung
        FROM DONVIQUYDOI d JOIN VACXIN v ON d.MaVX = v.MaVX
        ORDER BY v.TenVX, d.HeSoQuyDoi");

    public Task<DonViQuyDoi?> LayDonVi(string maVX, string maDonVi) => DocMot<DonViQuyDoi>(@"
        SELECT MaVX, MaDonVi, TenDonVi, HeSoQuyDoi, TrangThaiHoatDong FROM DONVIQUYDOI
        WHERE MaVX = @maVX AND MaDonVi = @maDonVi", new { maVX, maDonVi });

    public Task ThemDonVi(DonViQuyDoi donVi) => ThucThi(@"
        INSERT INTO DONVIQUYDOI (MaVX, MaDonVi, TenDonVi, HeSoQuyDoi) VALUES (@MaVX, @MaDonVi, @TenDonVi, @HeSoQuyDoi)", donVi);

    public Task DoiTrangThaiDonVi(string maVX, string maDonVi) => ThucThi(@"
        UPDATE DONVIQUYDOI SET TrangThaiHoatDong = 1 - TrangThaiHoatDong WHERE MaVX = @maVX AND MaDonVi = @maDonVi",
        new { maVX, maDonVi });

    /// <summary>Gọi thủ tục sp_PhanCongVacXinChoKho (Chương 3) – thủ tục tự kiểm tra nhiệt độ kho.</summary>
    public Task PhanCongVacXinChoKho(PhanCongYeuCau yc, string maNV) =>
        GoiThuTuc("dbo.sp_PhanCongVacXinChoKho", new { yc.MaKho, yc.MaVX, yc.MucTonToiThieu, yc.MucTonToiDa, MaNV = maNV });

    /// <summary>Sửa mức tồn tối thiểu / tối đa (ràng buộc CK_KV_Min, CK_KV_Max vẫn kiểm tra ở CSDL) và ghi nhật ký trước – sau.</summary>
    public Task CapNhatMucTon(PhanCongYeuCau yc, string maNV) => TrongGiaoDich(async (con, tx) =>
    {
        var cu = await con.QuerySingleOrDefaultAsync<KhoVacXin>(@"
            UPDATE KHO_VACXIN SET MucTonToiThieu = @MucTonToiThieu, MucTonToiDa = @MucTonToiDa, NgayCapNhat = SYSDATETIME()
            OUTPUT deleted.MaKho, deleted.MaVX, deleted.SoLuongTon, deleted.MucTonToiThieu, deleted.MucTonToiDa
            WHERE MaKho = @MaKho AND MaVX = @MaVX", yc, tx);
        if (cu is null) throw new LoiNghiepVu("Vắc xin chưa được phân công cho kho này.");
        static string Json(long min, long? max) => $"{{\"MucTonToiThieu\":{min},\"MucTonToiDa\":{(max?.ToString() ?? "null")}}}";
        await GhiNhatKy(con, tx, maNV, "SUA", "KHO_VACXIN", $"{yc.MaKho}-{yc.MaVX}",
            Json(cu.MucTonToiThieu, cu.MucTonToiDa), Json(yc.MucTonToiThieu, yc.MucTonToiDa));
        return 0;
    });
}

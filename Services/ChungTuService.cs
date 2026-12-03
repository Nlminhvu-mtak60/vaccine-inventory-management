using VaxStock.Models;
using VaxStock.Repositories;

namespace VaxStock.Services;

public interface IChungTuService<TPhieu, TDong>
    where TPhieu : ChungTu<TDong>
    where TDong : DongChungTu
{
    Task<ChiTietPhieu<TPhieu, TDong>> LayChiTiet(string ma);
    Task<string> Luu(string? ma, TPhieu phieu, NguoiDungHienTai nguoiDung);
    Task GhiSo(string ma, NguoiDungHienTai nguoiDung);
    Task Huy(string ma, string lyDo, NguoiDungHienTai nguoiDung);
}

public interface IPhieuXuatService : IChungTuService<PhieuXuat, DongPhieuXuat>
{
    Task<List<DeXuatLo>> DeXuatFefo(string maKho, string maVX, long soLuong);
}

/// <summary>
/// Nghiệp vụ chung của phiếu nhập và phiếu xuất: kiểm tra phiếu, hoàn thiện từng dòng
/// (vắc xin của lô, hệ số quy đổi, lượng cơ sở), lưu nháp, ghi sổ, hủy.
/// Lớp con chỉ bổ sung phần khác biệt qua phương thức virtual XuLyThemDong.
/// </summary>
public abstract class ChungTuService<TPhieu, TDong> : IChungTuService<TPhieu, TDong>
    where TPhieu : ChungTu<TDong>
    where TDong : DongChungTu
{
    protected readonly IChungTuRepository<TPhieu> Phieu;
    protected readonly ILoVacXinRepository Lo;
    protected readonly IDanhMucRepository DanhMuc;
    protected readonly ITonKhoRepository TonKho;

    protected ChungTuService(IChungTuRepository<TPhieu> phieu, ILoVacXinRepository lo,
        IDanhMucRepository danhMuc, ITonKhoRepository tonKho)
    {
        Phieu = phieu;
        Lo = lo;
        DanhMuc = danhMuc;
        TonKho = tonKho;
    }

    public async Task<ChiTietPhieu<TPhieu, TDong>> LayChiTiet(string ma)
    {
        var p = await Phieu.LayTheoMa(ma) ?? throw new LoiNghiepVu($"Không tìm thấy phiếu {ma}.");
        return new ChiTietPhieu<TPhieu, TDong> { phieu = p, dong = p.Dong };
    }

    public async Task<string> Luu(string? ma, TPhieu phieu, NguoiDungHienTai nguoiDung)
    {
        phieu.GanMa(ma);            // thêm mới: ma = null; sửa nháp: ma lấy từ đường dẫn
        phieu.KiemTraHopLe();       // kiểm tra phần đầu và từng dòng (đa hình theo loại phiếu)

        var soDong = 0;
        foreach (var dong in phieu.Dong)
        {
            soDong++;
            var lo = await Lo.LayTheoMa(dong.MaLo)
                     ?? throw new LoiNghiepVu($"Dòng {soDong}: không tìm thấy lô {dong.MaLo}.");
            var donVi = await DanhMuc.LayDonVi(lo.MaVX, dong.MaDonVi);
            if (donVi is null || !donVi.TrangThaiHoatDong)
                throw new LoiNghiepVu($"Dòng {soDong}: đơn vị {dong.MaDonVi} không thuộc vắc xin của lô hoặc đã ngừng dùng.");
            if (!await TonKho.DaPhanCong(dong.MaKho, lo.MaVX))
                throw new LoiNghiepVu($"Dòng {soDong}: vắc xin chưa được phân công cho kho {dong.MaKho}.");
            try
            {
                dong.HoanThien(soDong, lo, donVi);
            }
            catch (LoiNghiepVu ex)
            {
                throw new LoiNghiepVu($"Dòng {soDong}: {ex.Message}");
            }
            await XuLyThemDong(phieu, dong, lo);
        }
        await KiemTraNguoiKy(phieu);
        await KiemTraSauKhiHoanThien(phieu);
        phieu.TongTien = phieu.TinhTongTien();
        return await Phieu.Luu(phieu, nguoiDung.MaNV);
    }

    /// <summary>Điểm mở rộng cho lớp con (mặc định không làm gì).</summary>
    protected virtual Task XuLyThemDong(TPhieu phieu, TDong dong, LoVacXin lo) => Task.CompletedTask;

    /// <summary>Điểm mở rộng: kiểm tra trên toàn bộ các dòng sau khi đã hoàn thiện (mặc định không làm gì).</summary>
    protected virtual Task KiemTraSauKhiHoanThien(TPhieu phieu) => Task.CompletedTask;

    /// <summary>
    /// Người ký theo mẫu 01-VT / 02-VT (thủ kho, kế toán trưởng, lãnh đạo): không bắt buộc khi lập nháp,
    /// nhưng nếu chọn thì phải là nhân viên đang làm việc.
    /// </summary>
    private async Task KiemTraNguoiKy(TPhieu phieu)
    {
        phieu.MaNVThuKho = string.IsNullOrWhiteSpace(phieu.MaNVThuKho) ? null : phieu.MaNVThuKho.Trim();
        phieu.MaNVKeToan = string.IsNullOrWhiteSpace(phieu.MaNVKeToan) ? null : phieu.MaNVKeToan.Trim();
        phieu.MaNVLanhDao = string.IsNullOrWhiteSpace(phieu.MaNVLanhDao) ? null : phieu.MaNVLanhDao.Trim();
        var chon = new[] { ("Thủ kho", phieu.MaNVThuKho), ("Kế toán trưởng", phieu.MaNVKeToan), ("Lãnh đạo", phieu.MaNVLanhDao) }
            .Where(x => x.Item2 is not null).ToList();
        if (chon.Count == 0) return;
        var dangLam = (await DanhMuc.LayNhanVien()).Where(n => n.TrangThaiHoatDong).Select(n => n.MaNV).ToHashSet();
        foreach (var (vaiTro, ma) in chon)
            if (!dangLam.Contains(ma!))
                throw new LoiNghiepVu($"{vaiTro} ký phiếu ({ma}) không tồn tại hoặc đã ngừng làm việc.");
    }

    public async Task GhiSo(string ma, NguoiDungHienTai nguoiDung)
    {
        nguoiDung.YeuCauQuyenXacNhan();
        await Phieu.GhiSo(ma, nguoiDung.MaNV);
    }

    public async Task Huy(string ma, string lyDo, NguoiDungHienTai nguoiDung)
    {
        nguoiDung.YeuCauQuyenXacNhan();
        if (string.IsNullOrWhiteSpace(lyDo)) throw new LoiNghiepVu("Phải ghi lý do hủy.");
        await Phieu.Huy(ma, nguoiDung.MaNV, lyDo.Trim());
    }
}

public class PhieuNhapService : ChungTuService<PhieuNhap, DongPhieuNhap>
{
    public PhieuNhapService(IChungTuRepository<PhieuNhap> phieu, ILoVacXinRepository lo,
        IDanhMucRepository danhMuc, ITonKhoRepository tonKho) : base(phieu, lo, danhMuc, tonKho)
    {
    }

    /// <summary>
    /// Ghi đè: phiếu hoàn trả không do người dùng nhập giá mà tạm tính theo giá bình quân của lô;
    /// khi ghi sổ, thủ tục tính lại theo đúng giá đã cấp phát cho đơn vị trả.
    /// Các loại nhập khác giữ đơn giá người lập nhập.
    /// </summary>
    protected override async Task XuLyThemDong(PhieuNhap phieu, DongPhieuNhap dong, LoVacXin lo)
    {
        if (phieu.LaHoanTra)
            dong.GanGiaTamTinh(await Lo.DonGiaBinhQuan(lo.MaLo) ?? 0m);
    }
}

public class PhieuXuatService : ChungTuService<PhieuXuat, DongPhieuXuat>, IPhieuXuatService
{
    public PhieuXuatService(IChungTuRepository<PhieuXuat> phieu, ILoVacXinRepository lo,
        IDanhMucRepository danhMuc, ITonKhoRepository tonKho) : base(phieu, lo, danhMuc, tonKho)
    {
    }

    /// <summary>
    /// Ghi đè: phiếu cấp phát không dùng lô biệt trữ / hết hạn; đơn giá xuất không do người dùng nhập
    /// mà lấy giá bình quân gia quyền hiện tại của lô (giá tạm tính; thủ tục ghi sổ tính lại khi ghi sổ).
    /// </summary>
    protected override async Task XuLyThemDong(PhieuXuat phieu, DongPhieuXuat dong, LoVacXin lo)
    {
        if (phieu.LoaiXuat == "CAP_PHAT" && !lo.DuocCapPhat(phieu.NgayLap))
            throw new LoiNghiepVu($"Dòng {dong.SoDong}: lô {lo.SoLo} đang biệt trữ hoặc đã hết hạn, không được cấp phát.");
        var donGiaCoSo = await Lo.DonGiaBinhQuan(lo.MaLo) ?? 0m;
        dong.GanGiaTamTinh(donGiaCoSo);
    }

    /// <summary>
    /// FEFO (GSP): với phiếu cấp phát, so sánh lô người lập chọn với đề xuất của sp_DeXuatFEFO cho cùng kho – vắc xin
    /// và cùng tổng lượng. Dòng lấy nhiều hơn lượng đề xuất của lô đó (tức là vượt lên trước lô hết hạn sớm hơn)
    /// bắt buộc ghi lý do chọn lô. Nếu kho không đủ hàng đủ điều kiện thì bỏ qua, việc thiếu hàng do thủ tục ghi sổ chặn.
    /// </summary>
    protected override async Task KiemTraSauKhiHoanThien(PhieuXuat phieu)
    {
        if (phieu.LoaiXuat != "CAP_PHAT") return;               // xuất hủy, trả NCC chọn lô theo quyết định xử lý
        foreach (var nhom in phieu.Dong.GroupBy(d => (d.MaKho, d.MaVX)))
        {
            var tong = nhom.Sum(d => d.SoLuongCoSo);
            var deXuat = await TonKho.DeXuatFefo(nhom.Key.MaKho, nhom.Key.MaVX, tong);
            if (deXuat.Sum(x => x.LuongDeXuat) < tong) continue;
            var luongDeXuat = deXuat.ToDictionary(x => x.MaLo, x => x.LuongDeXuat);
            var luongChon = nhom.GroupBy(d => d.MaLo).ToDictionary(g => g.Key, g => g.Sum(d => d.SoLuongCoSo));
            var goiY = string.Join(", ", deXuat.Select(x => $"{x.SoLo} ({x.LuongDeXuat})"));
            foreach (var dong in nhom)
            {
                var vuot = luongChon[dong.MaLo] > luongDeXuat.GetValueOrDefault(dong.MaLo);
                if (vuot && string.IsNullOrWhiteSpace(dong.LyDoChonLo))
                    throw new LoiNghiepVu(
                        $"Dòng {dong.SoDong}: lô {dong.SoLo ?? dong.MaLo} không theo thứ tự FEFO (đề xuất: {goiY}). " +
                        "Phải ghi lý do chọn lô.");
            }
        }
    }

    public Task<List<DeXuatLo>> DeXuatFefo(string maKho, string maVX, long soLuong)
    {
        if (soLuong <= 0) throw new LoiNghiepVu("Số lượng cần xuất phải lớn hơn 0.");
        return TonKho.DeXuatFefo(maKho, maVX, soLuong);
    }
}

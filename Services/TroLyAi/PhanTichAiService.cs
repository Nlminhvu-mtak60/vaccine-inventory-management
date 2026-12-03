using VaxStock.Models;
using VaxStock.Repositories;

namespace VaxStock.Services.TroLyAi;

public interface IPhanTichAiService
{
    Task<KetQuaPhanTichAi> PhanTich(decimal alpha = 0.35m, int soTuanCho = 2, string? maKho = null);
}

/// <summary>
/// Phân tích thông minh dựa trên dữ liệu lịch sử kho:
/// 1) Dự báo nhu cầu cấp phát theo tuần bằng làm mịn hàm mũ (Exponential Smoothing) → đề xuất nhập hàng.
/// 2) Cảnh báo lô có nguy cơ không kịp cấp phát hết trước hạn dùng theo thứ tự FEFO.
/// 3) Phát hiện bất thường điều kiện bảo quản sớm (lệch > 2σ so với 14 lần đo gần nhất hoặc tăng liên tiếp 3 lần đo).
/// </summary>
public class PhanTichAiService : IPhanTichAiService
{
    private readonly IPhanTichAiRepository _repo;

    public PhanTichAiService(IPhanTichAiRepository repo)
    {
        _repo = repo;
    }

    public async Task<KetQuaPhanTichAi> PhanTich(decimal alpha = 0.35m, int soTuanCho = 2, string? maKho = null)
    {
        alpha = Math.Clamp(alpha, 0.10m, 0.90m);
        soTuanCho = Math.Clamp(soTuanCho, 1, 12);

        var dsVx = await _repo.LayVacXinHoatDong();
        var lichSu = await _repo.LayLichSuCapPhat();
        var tonLo = await _repo.LayTonKhaDungTheoLo();
        var nhatKy = await _repo.LayNhatKyNhietDo(maKho);

        var homNay = DateTime.Today;
        var duBao = TinhDuBaoVaDeXuat(dsVx, lichSu, tonLo, alpha, soTuanCho, homNay);
        var nguyCo = TinhNguyCoHetHanFefo(duBao, tonLo);
        var batThuong = PhatHienBatThuongNhietDo(nhatKy);

        return new KetQuaPhanTichAi
        {
            PhuongPhap = "LAM_MIN_MU",
            Alpha = alpha,
            SoTuanCho = soTuanCho,
            NgayPhanTich = homNay,
            DuBao = duBao,
            NguyCoHetHan = nguyCo,
            BatThuongBaoQuan = batThuong
        };
    }

    private static DateTime DauTuan(DateTime ngay)
    {
        int diff = (7 + (ngay.DayOfWeek - DayOfWeek.Monday)) % 7;
        return ngay.Date.AddDays(-diff);
    }

    private static List<DuBaoVacXin> TinhDuBaoVaDeXuat(
        List<VacXin> dsVx,
        List<DongCapPhatLichSu> lichSu,
        List<TonKhoLo> tonLo,
        decimal alpha,
        int soTuanCho,
        DateTime homNay)
    {
        var tuanCuoi = DauTuan(homNay);
        var tuanDau = lichSu.Count > 0 ? DauTuan(lichSu.Min(x => x.NgayGhiSo)) : tuanCuoi;
        var danhSachTuan = new List<DateTime>();
        for (var t = tuanDau; t <= tuanCuoi; t = t.AddDays(7))
            danhSachTuan.Add(t);

        var tonTheoVx = tonLo.GroupBy(x => x.MaVX).ToDictionary(g => g.Key, g => g.Sum(x => x.TonLo));
        var lichSuTheoVx = lichSu.GroupBy(x => x.MaVX).ToDictionary(
            g => g.Key,
            g => g.GroupBy(r => DauTuan(r.NgayGhiSo)).ToDictionary(wg => wg.Key, wg => wg.Sum(r => r.SoLuongCoSo))
        );

        var ketQua = new List<DuBaoVacXin>();
        double a = (double)alpha;

        foreach (var vx in dsVx)
        {
            lichSuTheoVx.TryGetValue(vx.MaVX, out var theoTuan);
            var chuoi = danhSachTuan.Select(t => theoTuan != null && theoTuan.TryGetValue(t, out var v) ? (double)v : 0d).ToList();
            long tongXuat = (long)chuoi.Sum();
            long tonKhaDung = tonTheoVx.TryGetValue(vx.MaVX, out var tk) ? tk : 0;

            double duBaoTuan = 0;
            double canDuoi = 0;
            double canTren = 0;
            decimal? mape = null;

            if (chuoi.Count > 0 && tongXuat > 0)
            {
                // Làm mịn hàm mũ đơn: F_1 = y_1, F_{t+1} = alpha * y_t + (1 - alpha) * F_t
                double f = chuoi[0];
                var saiSo = new List<double>();
                var saiSoPhanTram = new List<double>();

                for (int i = 1; i < chuoi.Count; i++)
                {
                    double err = chuoi[i] - f;
                    saiSo.Add(err);
                    if (chuoi[i] > 0)
                        saiSoPhanTram.Add(Math.Abs(err) / chuoi[i] * 100.0);
                    f = a * chuoi[i] + (1.0 - a) * f;
                }

                duBaoTuan = f;
                double se = 0;
                if (saiSo.Count > 1)
                {
                    double meanErr = saiSo.Average();
                    se = Math.Sqrt(saiSo.Sum(e => (e - meanErr) * (e - meanErr)) / (saiSo.Count - 1));
                }
                else if (saiSo.Count == 1)
                {
                    se = Math.Abs(saiSo[0]);
                }

                // Khoảng tin cậy 90% hai phía (cận trên 95% một phía: z = 1.645)
                canDuoi = Math.Max(0, duBaoTuan - 1.645 * se);
                canTren = duBaoTuan + 1.645 * se;

                if (saiSoPhanTram.Count > 0)
                    mape = Math.Round((decimal)saiSoPhanTram.Average(), 1);
            }

            long luongDeXuat = (long)Math.Max(0, Math.Ceiling(canTren * soTuanCho - tonKhaDung));

            ketQua.Add(new DuBaoVacXin
            {
                MaVX = vx.MaVX,
                TenVX = vx.TenVX,
                DonViCoSo = vx.DonViCoSo,
                SoTuanLichSu = danhSachTuan.Count,
                TongXuatLichSu = tongXuat,
                DuBaoTuan = Math.Round((decimal)duBaoTuan, 1),
                CanDuoi = Math.Round((decimal)canDuoi, 1),
                CanTren = Math.Round((decimal)canTren, 1),
                SaiSoPhanTram = mape,
                TonKhaDung = tonKhaDung,
                SoTuanCho = soTuanCho,
                LuongDeXuatNhap = luongDeXuat,
                CanhBaoThieuHang = luongDeXuat > 0
            });
        }

        return ketQua.OrderByDescending(x => x.CanhBaoThieuHang).ThenByDescending(x => x.LuongDeXuatNhap).ThenBy(x => x.MaVX).ToList();
    }

    private static List<NguyCoHetHanLo> TinhNguyCoHetHanFefo(List<DuBaoVacXin> dsDuBao, List<TonKhoLo> tonLo)
    {
        var duBaoMap = dsDuBao.ToDictionary(x => x.MaVX, x => x.DuBaoTuan);
        var ketQua = new List<NguyCoHetHanLo>();

        foreach (var nhom in tonLo.GroupBy(x => x.MaVX))
        {
            var duBaoTuan = duBaoMap.TryGetValue(nhom.Key, out var db) ? db : 0m;
            long tonCongDon = 0;

            foreach (var lo in nhom.OrderBy(x => x.HanSuDung).ThenBy(x => x.MaLo))
            {
                tonCongDon += lo.TonLo;
                var soTuanConLai = Math.Max(0m, lo.SoNgayConHan / 7m);
                var nhuCauDenHan = Math.Round(duBaoTuan * soTuanConLai, 1);

                // Chỉ cảnh báo lô sắp hết hạn trong vòng 180 ngày mà tồn cộng dồn FEFO vượt nhu cầu dự báo đến hạn
                if (lo.SoNgayConHan <= 180 && tonCongDon > nhuCauDenHan)
                {
                    var luongVuot = (long)Math.Ceiling(tonCongDon - nhuCauDenHan);
                    var luongNguyCo = Math.Min(lo.TonLo, luongVuot);
                    if (luongNguyCo <= 0) continue;

                    ketQua.Add(new NguyCoHetHanLo
                    {
                        MaKho = lo.MaKho,
                        TenKho = lo.TenKho,
                        MaLo = lo.MaLo,
                        SoLo = lo.SoLo,
                        MaVX = lo.MaVX,
                        TenVX = lo.TenVX,
                        DonViCoSo = lo.DonViCoSo,
                        HanSuDung = lo.HanSuDung,
                        SoNgayConLai = lo.SoNgayConHan,
                        TonLo = lo.TonLo,
                        TonCongDonFefo = tonCongDon,
                        NhuCauDuBaoDenHan = nhuCauDenHan,
                        LuongNguyCo = luongNguyCo,
                        MucDo = lo.SoNgayConHan <= 45 ? "CAO" : "TRUNG_BINH"
                    });
                }
            }
        }

        return ketQua.OrderBy(x => x.SoNgayConLai).ThenByDescending(x => x.LuongNguyCo).ToList();
    }

    private static List<BatThuongBaoQuan> PhatHienBatThuongNhietDo(List<LanDoNhietDo> nhatKy)
    {
        var ketQua = new List<BatThuongBaoQuan>();

        foreach (var nhomKho in nhatKy.GroupBy(x => x.MaKho))
        {
            var ds = nhomKho.OrderBy(x => x.NgayDo).ThenBy(x => x.GioDo).ToList();

            for (int i = 0; i < ds.Count; i++)
            {
                var cur = ds[i];
                var cuaSo = ds.Skip(Math.Max(0, i - 14)).Take(Math.Min(14, i)).Select(x => (double)x.NhietDo).ToList();

                decimal? tb14 = null;
                decimal? sd14 = null;
                decimal? zScore = null;
                bool lech2Sigma = false;

                if (cuaSo.Count >= 3)
                {
                    double mean = cuaSo.Average();
                    double variance = cuaSo.Sum(v => (v - mean) * (v - mean)) / (cuaSo.Count - 1);
                    double sd = Math.Sqrt(variance);
                    tb14 = Math.Round((decimal)mean, 2);
                    sd14 = Math.Round((decimal)sd, 2);
                    if (sd > 0.0001)
                    {
                        double z = ((double)cur.NhietDo - mean) / sd;
                        zScore = Math.Round((decimal)z, 2);
                        if (Math.Abs(z) > 2.0)
                            lech2Sigma = true;
                    }
                }

                bool tang3Lan = i >= 2
                    && ds[i].NhietDo > ds[i - 1].NhietDo
                    && ds[i - 1].NhietDo > ds[i - 2].NhietDo
                    && (ds[i].NhietDo - ds[i - 2].NhietDo) >= 0.5m;

                if (!lech2Sigma && !tang3Lan) continue;

                var loai = lech2Sigma && tang3Lan
                    ? "LECH_2_SIGMA_VA_TANG_3_LAN"
                    : lech2Sigma ? "LECH_2_SIGMA" : "TANG_3_LAN_LIEN_TIEP";

                var moTa = new List<string>();
                if (lech2Sigma)
                    moTa.Add($"Lệch {zScore:+#.##;-#.##}σ so với TB 14 lần gần nhất ({tb14}°C ± {sd14}°C)");
                if (tang3Lan)
                    moTa.Add($"Nhiệt độ tăng liên tiếp 3 lần đo ({ds[i - 2].NhietDo}°C → {ds[i - 1].NhietDo}°C → {cur.NhietDo}°C)");
                if (!cur.VuotNguong)
                    moTa.Add("chưa vượt ngưỡng kho nhưng cần theo dõi sớm");

                ketQua.Add(new BatThuongBaoQuan
                {
                    MaNKBQ = cur.MaNKBQ,
                    MaKho = cur.MaKho,
                    TenKho = cur.TenKho,
                    NgayDo = cur.NgayDo,
                    GioDo = cur.GioDo,
                    BuoiDo = cur.BuoiDo,
                    NhietDo = cur.NhietDo,
                    NhietDoMinApDung = cur.NhietDoMinApDung,
                    NhietDoMaxApDung = cur.NhietDoMaxApDung,
                    TrungBinh14 = tb14,
                    DoLechChuan14 = sd14,
                    ZScore = zScore,
                    LoaiBatThuong = loai,
                    MucDo = cur.VuotNguong || (lech2Sigma && tang3Lan) ? "CAO" : "TRUNG_BINH",
                    NoiDung = string.Join("; ", moTa),
                    VuotNguong = cur.VuotNguong,
                    DaXuLy = cur.DaXuLy
                });
            }
        }

        return ketQua.OrderByDescending(x => x.NgayDo).ThenByDescending(x => x.GioDo).ToList();
    }
}

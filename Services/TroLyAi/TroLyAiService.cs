using System.Text.Json;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Options;
using VaxStock.Data;
using VaxStock.Models;
using VaxStock.Repositories;

namespace VaxStock.Services.TroLyAi;

public interface ITroLyAiService
{
    Task<KetQuaAi> Hoi(HoiAiYeuCau yeuCau, NguoiDungHienTai nguoiDung);
}

/// <summary>
/// Trợ lý AI hỏi đáp dữ liệu kho bằng tiếng Việt:
/// 1) mô hình ngôn ngữ chuyển câu hỏi thành một câu SELECT trên các view cho phép;
/// 2) câu lệnh được kiểm tra rồi chạy dưới quyền app_ai (chỉ đọc view);
/// 3) mô hình tóm tắt kết quả thành câu trả lời. AI không bao giờ ghi hay sửa dữ liệu.
/// Lớp này chỉ phụ thuộc vào interface (IMoHinhNgonNgu, IBoKiemTraSql, ITroLyAiRepository).
/// </summary>
public class TroLyAiService : ITroLyAiService
{
    private const int SoDongToiDa = 100;

    private const string MoTaDuLieu = """
        Các view được phép dùng (SQL Server, schema dbo). Số lượng tính theo đơn vị cơ sở của vắc xin (bơm tiêm, lọ, tuýp).
        - v_TonKhoLo(MaKho, TenKho, MaLo, SoLo, MaVX, TenVX, DonViCoSo, HanSuDung, TrangThaiSuDung['CHO_PHEP'|'KHOA'(đang biệt trữ)], TonLo, SoNgayConHan, TonDuDieuKien): tồn của từng lô tại từng kho; chỉ quan tâm dòng TonLo > 0.
        - v_TonKhoVacXin(MaKho, TenKho, MaVX, TenVX, DonViCoSo, SoLuongTon, MucTonToiThieu, MucTonToiDa, NgayCapNhat): số tồn theo cặp kho – vắc xin.
        - v_DonGiaLo(MaLo, LuongTon, GiaTriTon, DonGiaBinhQuan): giá trị tồn và đơn giá bình quân gia quyền (đồng / đơn vị cơ sở) của lô.
        - v_ChungTu(Huong['NHAP'|'XUAT'], MaPhieu, Loai[nhập: 'NHAP_NGOAI'|'KHOI_TAO'(tồn đầu)|'HOAN_TRA'(phòng tiêm trả lại); xuất: 'CAP_PHAT'|'HUY_HANG'|'TRA_NCC'(trả nhà cung cấp)], NgayLap, ThoiDiemGhiSo, TrangThai['NHAP'(nháp)|'DA_GHI_SO'|'HUY'], DoiTac, MaNVLap, NguoiLap, NguoiXacNhan, TongTien, LyDoHuy, ThoiDiemHuy).
        - v_ChiTietNhap(MaPN, LoaiNhap, ThoiDiemGhiSo, TenNCC, MaKho, TenKho, MaVX, TenVX, MaLo, SoLo, HanSuDung, SoLuongCoSo, DonViCoSo, DonGiaCoSo, ThanhTien): dòng nhập đã ghi sổ.
        - v_ChiTietXuat(MaPX, LoaiXuat['CAP_PHAT'|'HUY_HANG'|'TRA_NCC'], ThoiDiemGhiSo, MaDVN, TenDVN, MaKho, TenKho, MaVX, TenVX, MaLo, SoLo, SoLuongCoSo, DonViCoSo, DonGiaCoSo, ThanhTien): dòng xuất đã ghi sổ.
        - v_CapPhatThang(MaVX, TenVX, Nam, Thang, SoLuong, GiaTri): lượng cấp phát đã ghi sổ theo tháng.
        - v_NhietDo(MaNKBQ, MaKho, TenKho, NgayDo, GioDo, BuoiDo['SANG'|'CHIEU'|'BO_SUNG'], NhietDo, DoAm, NhietDoMinApDung, NhietDoMaxApDung, DoAmMaxApDung, VuotNguong(bit), DaXuLy(bit), BienPhapXuLy, NguoiGhi, NguoiXuLy, GhiChu).
        Tên vắc xin, kho là tiếng Việt có dấu; khi lọc theo tên hãy dùng LIKE N'%...%'.
        """;

    private readonly IMoHinhNgonNgu _moHinh;
    private readonly IBoKiemTraSql _kiemTra;
    private readonly ITroLyAiRepository _kho;
    private readonly ILogger<TroLyAiService> _log;
    private readonly int _soNgayCanhBao;

    public TroLyAiService(IMoHinhNgonNgu moHinh, IBoKiemTraSql kiemTra, ITroLyAiRepository kho,
        ILogger<TroLyAiService> log, IOptions<CauHinhCanhBao> canhBao)
    {
        _moHinh = moHinh;
        _kiemTra = kiemTra;
        _kho = kho;
        _log = log;
        _soNgayCanhBao = canhBao.Value.SoNgayTruocHan;
    }

    public async Task<KetQuaAi> Hoi(HoiAiYeuCau yeuCau, NguoiDungHienTai nguoiDung)
    {
        var cauHoi = (yeuCau.CauHoi ?? "").Trim();
        if (string.IsNullOrWhiteSpace(cauHoi)) throw new LoiNghiepVu("Hãy nhập câu hỏi.");
        if (cauHoi.Length > 1000) throw new LoiNghiepVu("Câu hỏi quá dài (tối đa 1000 ký tự).");

        var ten = nguoiDung.TenDangNhap;
        var nguCanh = TaoNguCanh(yeuCau.TrangHienTai, nguoiDung);
        var lichSu = ChuanHoaLichSu(yeuCau.LichSu);
        string? sql = null;
        try
        {
            // Bước 1: sinh câu lệnh SQL (có đủ lịch sử hội thoại để hiểu câu hỏi nối tiếp)
            var hoiThoaiB1 = new List<TinNhanAi>(lichSu)
            {
                new() { VaiTro = "user", NoiDung = cauHoi }
            };
            var buoc1 = await _moHinh.Hoi(HuongDanSinhSql(nguCanh), hoiThoaiB1);
            var j = DocJson(buoc1);
            if (!j.TryGetProperty("can_du_lieu", out var can) || can.ValueKind != JsonValueKind.True)
            {
                var traLoiNgay = j.TryGetProperty("tra_loi", out var t) ? t.GetString() ?? "" : "";
                await GhiNhatKy(ten, cauHoi, null, null, null);
                return new KetQuaAi { TraLoi = traLoiNgay };
            }
            sql = _kiemTra.KiemTra(j.TryGetProperty("sql", out var s) ? s.GetString() ?? "" : "");

            // Bước 2: chạy câu lệnh dưới quyền app_ai (tự sửa SQL 1 lần nếu SQL Server báo lỗi)
            (List<string> cot, List<Dictionary<string, object?>> dong) ketQuaSql;
            try
            {
                ketQuaSql = await _kho.ChayChiDoc(sql, SoDongToiDa);
            }
            catch (SqlException exSql)
            {
                _log.LogInformation("SQL lần 1 lỗi, thử sửa lại: {Loi}", exSql.Message);
                var hoiSua = new List<TinNhanAi>(hoiThoaiB1)
                {
                    new() { VaiTro = "model", NoiDung = buoc1 },
                    new()
                    {
                        VaiTro = "user",
                        NoiDung = $"Câu SQL vừa sinh bị lỗi SQL Server: {exSql.Message}\nHãy sửa lại câu SELECT đúng cú pháp T-SQL và tên cột của các view, trả về duy nhất JSON theo định dạng ban đầu."
                    }
                };
                var buocSua = await _moHinh.Hoi(HuongDanSinhSql(nguCanh), hoiSua);
                var jSua = DocJson(buocSua);
                sql = _kiemTra.KiemTra(jSua.TryGetProperty("sql", out var s2) ? s2.GetString() ?? "" : "");
                ketQuaSql = await _kho.ChayChiDoc(sql, SoDongToiDa);
            }

            // Bước 3: tóm tắt kết quả (giữ mạch hội thoại để trả lời tự nhiên, đúng ý hỏi nối)
            var hoiThoaiB3 = new List<TinNhanAi>(lichSu)
            {
                new()
                {
                    VaiTro = "user",
                    NoiDung = $"Câu hỏi hiện tại: {cauHoi}\nCâu lệnh SQL đã chạy: {sql}\nSố dòng trả về: {ketQuaSql.dong.Count}\nKết quả JSON: {JsonSerializer.Serialize(ketQuaSql.dong.Take(60))}"
                }
            };
            var traLoi = await _moHinh.Hoi(HuongDanTomTat(nguCanh), hoiThoaiB3);
            await GhiNhatKy(ten, cauHoi, sql, ketQuaSql.dong.Count, null);
            return new KetQuaAi { TraLoi = traLoi.Trim(), Sql = sql, Cot = ketQuaSql.cot, Dong = ketQuaSql.dong };
        }
        catch (Exception ex) when (ex is not LoiNghiepVu)
        {
            _log.LogWarning(ex, "Lỗi trợ lý AI");
            await GhiNhatKy(ten, cauHoi, sql, null, ex.Message);
            throw new LoiNghiepVu("Trợ lý AI chưa trả lời được: " + (ex is SqlException se ? ThongBaoLoiSql.Tao(se) : ex.Message));
        }
    }

    private string TaoNguCanh(string? trangHienTai, NguoiDungHienTai nd) =>
        $"Hôm nay là {DateTime.Today:yyyy-MM-dd}. " +
        $"Ngưỡng cảnh báo sắp hết hạn của hệ thống: {_soNgayCanhBao} ngày. " +
        $"Người đang hỏi: {nd.HoTen} (Mã {nd.MaNV}, vai trò {nd.VaiTro}, {(nd.DuocXacNhan ? "CÓ quyền xác nhận/ghi sổ/hủy phiếu và mở biệt trữ" : "KHÔNG có quyền xác nhận/ghi sổ — chỉ lập phiếu nháp")}). " +
        (string.IsNullOrWhiteSpace(trangHienTai) ? "" : $"Màn hình người dùng đang mở: {trangHienTai}.");

    private static List<TinNhanAi> ChuanHoaLichSu(List<TinNhanAi>? goc)
    {
        var kq = new List<TinNhanAi>();
        if (goc is null || goc.Count == 0) return kq;
        foreach (var t in goc.TakeLast(10))
        {
            var noiDung = (t.NoiDung ?? "").Trim();
            if (string.IsNullOrEmpty(noiDung)) continue;
            if (noiDung.Length > 1200) noiDung = noiDung[..1200] + "…";
            var vaiTro = t.VaiTro == "model" ? "model" : "user";
            if (vaiTro == "model" && !string.IsNullOrWhiteSpace(t.Sql))
                noiDung += $"\n[SQL đã chạy ở lượt này: {t.Sql}]";
            // Gemini yêu cầu luân phiên user/model và bắt đầu bằng user
            if (kq.Count == 0 && vaiTro != "user") continue;
            if (kq.Count > 0 && kq[^1].VaiTro == vaiTro)
                kq[^1].NoiDung += "\n" + noiDung;
            else
                kq.Add(new TinNhanAi { VaiTro = vaiTro, NoiDung = noiDung });
        }
        if (kq.Count > 0 && kq[^1].VaiTro == "user")
            kq.RemoveAt(kq.Count - 1);
        return kq;
    }

    private static string HuongDanSinhSql(string nguCanh) => $$"""
        Bạn là VaxPet — trợ lý dữ liệu thông minh của phần mềm quản lý kho vắc xin VaxStock.
        Ngữ cảnh hiện tại: {{nguCanh}}
        {{MoTaDuLieu}}
        Nhiệm vụ: đọc toàn bộ lịch sử hội thoại và câu hỏi mới nhất bằng tiếng Việt, rồi trả về DUY NHẤT một đối tượng JSON, không kèm chữ nào khác:
        {"can_du_lieu": true|false, "sql": "<một câu SELECT T-SQL hoặc chuỗi rỗng>", "tra_loi": "<câu trả lời nếu không cần truy vấn thêm>"}

        QUY TẮC HIỂU NGỮ CẢNH (RẤT QUAN TRỌNG):
        1. Luôn bám sát lịch sử hội thoại! Nếu người dùng hỏi nối ngắn gọn (ví dụ: "cụ thể là bao nhiêu ngày", "lô đó ở kho nào", "chi tiết hơn", "trả lời", "còn kho kia thì sao"), hãy hiểu họ đang nói tiếp về đối tượng/lô/kho ở lượt ngay trước đó — TUYỆT ĐỐI không quên ngữ cảnh hay chào lại từ đầu.
        2. Nếu số liệu ở lượt trước đã trả lời đủ câu hỏi nối tiếp, đặt can_du_lieu = false và trả lời thẳng, rõ ràng, tự nhiên dựa trên dữ liệu đó.
        3. Nếu câu hỏi nối tiếp cần thêm chi tiết chưa có ở lượt trước (ví dụ hỏi thêm kho, số lô, hạn dùng, giá trị, danh sách đầy đủ...), đặt can_du_lieu = true và viết câu SELECT lấy đủ thông tin đó.
        4. Quy tắc cho sql: chỉ một câu SELECT (được dùng WITH), chỉ đọc các view ở trên, luôn có TOP {{SoDongToiDa}}, đặt bí danh cột bằng tiếng Việt không dấu dễ hiểu, không dùng dấu chấm phẩy, không chú thích.
        5. Nếu câu hỏi yêu cầu thêm, sửa, xóa, ghi sổ hay hủy dữ liệu thì can_du_lieu = false và hướng dẫn ngắn gọn thao tác trên màn hình tương ứng (nhắc quyền xác nhận nếu người dùng không có quyền).
        """;

    private static string HuongDanTomTat(string nguCanh) => $$"""
        Bạn là VaxPet — trợ lý kho vắc xin thông minh, thân thiện.
        Ngữ cảnh hiện tại: {{nguCanh}}
        Dựa vào lịch sử hội thoại, câu hỏi hiện tại và kết quả truy vấn (JSON), hãy trả lời ngắn gọn, đúng trọng tâm bằng tiếng Việt cho nhân viên kho:
        - Nêu rõ con số chính, tên vắc xin, số lô, kho và số ngày còn hạn (nếu có).
        - Nếu người dùng hỏi nối tiếp (ví dụ "cụ thể bao nhiêu ngày", "lô đó ở đâu"), trả lời trực tiếp vào trọng tâm câu hỏi nối, không lặp lại lời chào.
        - Nếu được hỏi gợi ý hướng xử lý (FEFO, nhập thêm hàng, xử lý nhiệt độ vượt ngưỡng...), nêu rõ bước nên làm tiếp theo theo quyền của người dùng và ghi rõ quyết định thuộc người có thẩm quyền.
        - Không bịa số liệu ngoài kết quả. Không dùng bảng Markdown (có thể dùng **in đậm** và gạch đầu dòng ngắn gọn).
        """;

    private static JsonElement DocJson(string text)
    {
        var a = text.IndexOf('{');
        var b = text.LastIndexOf('}');
        if (a < 0 || b <= a) throw new LoiNghiepVu("Trợ lý AI trả về sai định dạng, hãy hỏi lại.");
        try
        {
            using var doc = JsonDocument.Parse(text[a..(b + 1)]);
            return doc.RootElement.Clone();
        }
        catch (JsonException)
        {
            throw new LoiNghiepVu("Trợ lý AI trả về sai định dạng, hãy hỏi lại.");
        }
    }

    private async Task GhiNhatKy(string ten, string cauHoi, string? sql, int? soDong, string? loi)
    {
        try { await _kho.GhiNhatKy(ten, cauHoi, sql, soDong, loi); }
        catch (Exception ex) { _log.LogWarning(ex, "Không ghi được NHATKY_AI"); }
    }
}

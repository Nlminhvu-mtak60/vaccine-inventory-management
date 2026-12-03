using Microsoft.AspNetCore.Mvc;
using VaxStock.Models;
using VaxStock.Services;
using VaxStock.Services.TroLyAi;

namespace VaxStock.Controllers;

/// <summary>Tồn kho, cảnh báo, thẻ kho.</summary>
[Route("api")]
public class TonKhoController : ApiControllerBase
{
    private readonly ITonKhoService _tonKho;

    public TonKhoController(ITonKhoService tonKho)
    {
        _tonKho = tonKho;
    }

    [HttpGet("tonkho")]
    public Task<KetQuaTonKho> TonKho(string? kho, string? vx) => _tonKho.LayTonKho(kho, vx);

    [HttpGet("canhbao")]
    public Task<KetQuaCanhBao> CanhBao() => _tonKho.LayCanhBao();

    [HttpGet("thekho")]
    public Task<TheKho> LayTheKho(string kho, string vx, DateTime tu, DateTime den) => _tonKho.LayTheKho(kho, vx, tu, den);
}

/// <summary>Điều kiện bảo quản: nhật ký nhiệt độ, độ ẩm.</summary>
[Route("api/baoquan")]
public class BaoQuanController : ApiControllerBase
{
    private readonly IBaoQuanService _baoQuan;

    public BaoQuanController(IBaoQuanService baoQuan)
    {
        _baoQuan = baoQuan;
    }

    [HttpGet]
    public Task<TongHopBaoQuan> TongHop(string? kho) => _baoQuan.TongHop(kho);

    [HttpGet("so")]
    public Task<SoNhietDoThang> SoThang(string kho, int thang, int nam) => _baoQuan.LaySoThang(kho, thang, nam);

    [HttpPost]
    public Task<KetQuaLanDo> GhiLanDo(LanDoMoi lanDo) => _baoQuan.GhiLanDo(lanDo, NguoiDung);

    [HttpPost("{ma}/xuly")]
    public async Task<IActionResult> XuLy(string ma, XuLyYeuCau yc)
    {
        await _baoQuan.GhiXuLy(ma, yc.BienPhapXuLy, NguoiDung);
        return Ok();
    }
}

/// <summary>Báo cáo (thủ tục, hàm của Chương 3) và nhật ký thao tác.</summary>
[Route("api")]
public class BaoCaoController : ApiControllerBase
{
    private readonly IBaoCaoService _baoCao;

    public BaoCaoController(IBaoCaoService baoCao)
    {
        _baoCao = baoCao;
    }

    [HttpGet("baocao/nxt")]
    public Task<List<DongNhapXuatTon>> NhapXuatTon(DateTime tu, DateTime den, string? kho) =>
        _baoCao.NhapXuatTon(tu, den, kho);

    [HttpGet("baocao/capphat")]
    public Task<ThongKeCapPhat> CapPhat(int thang, int nam) => _baoCao.LayThongKeCapPhat(thang, nam);

    [HttpGet("baocao/giatri")]
    public Task<BaoCaoGiaTri> GiaTri() => _baoCao.GiaTriTon();

    [HttpGet("nhatky")]
    public Task<List<NhatKyThaoTac>> NhatKy(string? hanhDong, string? ngay, string? q) =>
        _baoCao.NhatKy(hanhDong, ngay, q);
}

/// <summary>Trợ lý AI hỏi đáp dữ liệu (chỉ đọc) và phân tích cảnh báo sớm.</summary>
[Route("api/ai")]
public class TroLyAiController : ApiControllerBase
{
    private readonly ITroLyAiService _troLy;
    private readonly IPhanTichAiService _phanTich;

    public TroLyAiController(ITroLyAiService troLy, IPhanTichAiService phanTich)
    {
        _troLy = troLy;
        _phanTich = phanTich;
    }

    [HttpPost("hoi")]
    public Task<KetQuaAi> Hoi(HoiAiYeuCau yc) => _troLy.Hoi(yc, NguoiDung);

    [HttpGet("phantich")]
    public Task<KetQuaPhanTichAi> PhanTich(decimal alpha = 0.35m, int soTuanCho = 2, string? maKho = null) =>
        _phanTich.PhanTich(alpha, soTuanCho, maKho);
}

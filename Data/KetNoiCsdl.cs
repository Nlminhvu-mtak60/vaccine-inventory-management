using Microsoft.Data.SqlClient;

namespace VaxStock.Data;

/// <summary>Trừu tượng hóa việc tạo kết nối, để repository không phụ thuộc chuỗi kết nối cụ thể.</summary>
public interface IKetNoiCsdl
{
    /// <summary>Kết nối chính của ứng dụng.</summary>
    SqlConnection TaoKetNoi();

    /// <summary>Kết nối riêng (không dùng chung pool) cho trợ lý AI.</summary>
    SqlConnection TaoKetNoiChiDoc();
}

public class KetNoiSqlServer : IKetNoiCsdl
{
    private readonly string _chuoiKetNoi;
    private readonly string _chuoiKetNoiChiDoc;

    public KetNoiSqlServer(IConfiguration cauHinh)
    {
        _chuoiKetNoi = cauHinh.GetConnectionString("Web")
            ?? throw new InvalidOperationException("Thiếu chuỗi kết nối 'Web' trong appsettings.json");
        var ai = cauHinh.GetConnectionString("Ai") ?? _chuoiKetNoi;
        _chuoiKetNoiChiDoc = new SqlConnectionStringBuilder(ai) { Pooling = false }.ConnectionString;
    }

    public SqlConnection TaoKetNoi() => new(_chuoiKetNoi);
    public SqlConnection TaoKetNoiChiDoc() => new(_chuoiKetNoiChiDoc);
}

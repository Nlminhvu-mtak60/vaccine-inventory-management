namespace VaxStock.Models;

/// <summary>
/// Lỗi vi phạm quy tắc nghiệp vụ (kế thừa Exception).
/// Được bắt ở Program.cs và trả về giao diện dạng { "loi": "..." } với mã 400.
/// </summary>
public class LoiNghiepVu : Exception
{
    public LoiNghiepVu(string thongBao) : base(thongBao)
    {
    }
}

/// <summary>Lỗi do người dùng không đủ quyền thực hiện thao tác (kế thừa LoiNghiepVu).</summary>
public class LoiKhongDuQuyen : LoiNghiepVu
{
    public LoiKhongDuQuyen(string thongBao) : base(thongBao)
    {
    }
}

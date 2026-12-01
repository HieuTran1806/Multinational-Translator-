# Use Case Diagrams — Multitional Translator

Tài liệu này chứa 12 sơ đồ Use Case tương ứng với danh sách Use Case chính thức trong [USE_CASES.md](USE_CASES.md).

- Mỗi sơ đồ là một Use Case độc lập, có mã UC tương ứng.
- Actor và phạm vi quyền được lấy theo tài liệu Use Case hiện hành: User/VISITOR, ADMIN, SUPER_ADMIN, System/TTS worker và Google Cloud TTS.
- Seller, Payment/Order, Dynamic RBAC và chức năng offline không thuộc phạm vi các sơ đồ này.
- Sơ đồ mô tả phạm vi nghiệp vụ ở mức Use Case, không thay thế đặc tả luồng, API hay ma trận phân quyền chi tiết.

## UC01 — Chọn và chuyển đổi ngôn ngữ

```plantuml
@startuml
left to right direction
actor User
rectangle "Multitional Translator — User Web" {
  usecase "Xem danh sách\nngôn ngữ khả dụng" as UC01A
  usecase "Chọn ngôn ngữ" as UC01B
  usecase "Chuyển đổi ngôn ngữ\ngiao diện và nội dung" as UC01C
}
User --> UC01A
User --> UC01B
UC01B .> UC01A : <<include>>
UC01B .> UC01C : <<include>>
@enduml
```

## UC02 — Kích hoạt quyền truy cập bằng QR

```plantuml
@startuml
left to right direction
actor User
actor "Access Grant Service" as GrantService
rectangle "Multitional Translator — QR Access" {
  usecase "Quét QR / nhập token" as UC02A
  usecase "Redeem QR" as UC02B
  usecase "Xác minh QR và\nAccess Package" as UC02C
  usecase "Tạo Access Grant\ngắn hạn theo thiết bị" as UC02D
  usecase "Kiểm tra / khôi phục\nphiên truy cập" as UC02E
}
User --> UC02A
User --> UC02B
User --> UC02E
UC02B .> UC02C : <<include>>
UC02B .> UC02D : <<include>>
GrantService --> UC02C
GrantService --> UC02D
GrantService --> UC02E
@enduml
```

## UC03 — Khám phá bản đồ và danh sách POI

```plantuml
@startuml
left to right direction
actor "User / VISITOR" as Visitor
rectangle "Multitional Translator — POI Discovery" {
  usecase "Khám phá POI" as UC03A
  usecase "Xem POI trên bản đồ" as UC03B
  usecase "Xem danh sách POI" as UC03C
  usecase "Tìm kiếm trong danh sách\nđã tải" as UC03D
  usecase "Chọn POI" as UC03E
}
Visitor --> UC03A
Visitor --> UC03B
Visitor --> UC03C
Visitor --> UC03D
Visitor --> UC03E
UC03A .> UC03B : <<include>>
UC03A .> UC03C : <<include>>
UC03C .> UC03D : <<extend>>
UC03B .> UC03E : <<extend>>
UC03C .> UC03E : <<extend>>
@enduml
```

## UC04 — Xem chi tiết POI

```plantuml
@startuml
left to right direction
actor "User / VISITOR" as Visitor
rectangle "Multitional Translator — POI Detail" {
  usecase "Xem chi tiết POI" as UC04A
  usecase "Xem thông tin và\nbản dịch POI" as UC04B
  usecase "Xem hình ảnh POI" as UC04C
  usecase "Xem nội dung audio\nđược cung cấp" as UC04D
}
Visitor --> UC04A
UC04A .> UC04B : <<include>>
UC04A .> UC04C : <<extend>>
UC04A .> UC04D : <<extend>>
@enduml
```

## UC05 — Phát audio thuyết minh POI

```plantuml
@startuml
left to right direction
actor "User / VISITOR" as Visitor
rectangle "Multitional Translator — POI Audio" {
  usecase "Phát audio thuyết minh" as UC05A
  usecase "Chọn audio theo\nngôn ngữ hiện tại" as UC05B
  usecase "Điều khiển phát audio" as UC05C
  usecase "Ghi nhận sự kiện\naudio_play" as UC05D
}
Visitor --> UC05A
Visitor --> UC05C
UC05A .> UC05B : <<include>>
UC05A .> UC05D : <<include>>
@enduml
```

## UC06 — Đăng nhập và kết thúc phiên quản trị

```plantuml
@startuml
left to right direction
actor ADMIN
actor SUPER_ADMIN
rectangle "Multitional Translator — Admin Authentication" {
  usecase "Đăng nhập quản trị" as UC06A
  usecase "Xác thực thông tin\nđăng nhập" as UC06B
  usecase "Tạo phiên quản trị" as UC06C
  usecase "Kết thúc phiên / Đăng xuất" as UC06D
}
ADMIN --> UC06A
SUPER_ADMIN --> UC06A
ADMIN --> UC06D
SUPER_ADMIN --> UC06D
UC06A .> UC06B : <<include>>
UC06A .> UC06C : <<include>>
@enduml
```

## UC07 — Quản lý POI và bản dịch

```plantuml
@startuml
left to right direction
actor ADMIN
rectangle "Multitional Translator — POI Administration" {
  usecase "Quản lý POI" as UC07A
  usecase "Tạo POI" as UC07B
  usecase "Xem / tìm POI" as UC07C
  usecase "Cập nhật POI" as UC07D
  usecase "Quản lý bản dịch POI" as UC07E
  usecase "Xuất bản / gỡ xuất bản POI" as UC07F
}
ADMIN --> UC07A
UC07A .> UC07B : <<include>>
UC07A .> UC07C : <<include>>
UC07A .> UC07D : <<include>>
UC07A .> UC07E : <<include>>
UC07A .> UC07F : <<include>>
@enduml
```

## UC08 — Quản lý hình ảnh, audio và tạo TTS

```plantuml
@startuml
left to right direction
actor ADMIN
actor "TTS Worker" as TTSWorker
actor "Google Cloud TTS" as GoogleTTS
rectangle "Multitional Translator — Media & TTS Administration" {
  usecase "Quản lý media POI" as UC08A
  usecase "Quản lý hình ảnh" as UC08B
  usecase "Quản lý audio" as UC08C
  usecase "Yêu cầu tạo audio TTS" as UC08D
  usecase "Xử lý TTS job" as UC08E
  usecase "Tổng hợp giọng nói" as UC08F
}
ADMIN --> UC08A
ADMIN --> UC08B
ADMIN --> UC08C
ADMIN --> UC08D
TTSWorker --> UC08E
UC08A .> UC08B : <<include>>
UC08A .> UC08C : <<include>>
UC08D .> UC08E : <<include>>
UC08E .> UC08F : <<include>>
GoogleTTS --> UC08F
@enduml
```

## UC09 — Quản lý QR truy cập

```plantuml
@startuml
left to right direction
actor ADMIN
rectangle "Multitional Translator — QR Administration" {
  usecase "Quản lý QR truy cập" as UC09A
  usecase "Phát hành QR" as UC09B
  usecase "Xem danh sách / trạng thái QR" as UC09C
  usecase "Thu hồi QR" as UC09D
  usecase "Ghi Audit Log cho\nthao tác QR" as UC09E
}
ADMIN --> UC09A
UC09A .> UC09B : <<include>>
UC09A .> UC09C : <<include>>
UC09A .> UC09D : <<include>>
UC09B .> UC09E : <<include>>
UC09D .> UC09E : <<include>>
@enduml
```

## UC10 — Quản lý tài khoản Admin

```plantuml
@startuml
left to right direction
actor SUPER_ADMIN
actor ADMIN as ManagedAdmin
rectangle "Multitional Translator — Admin Account Management" {
  usecase "Quản lý tài khoản ADMIN" as UC10A
  usecase "Tạo tài khoản ADMIN" as UC10B
  usecase "Tra cứu tài khoản ADMIN" as UC10C
  usecase "Cập nhật tên / trạng thái" as UC10D
  usecase "Reset mật khẩu" as UC10E
  usecase "Xóa mềm tài khoản ADMIN" as UC10F
  usecase "Ghi Audit Log" as UC10G
}
SUPER_ADMIN --> UC10A
ManagedAdmin --> UC10C : "đối tượng được tra cứu"
UC10A .> UC10B : <<include>>
UC10A .> UC10C : <<include>>
UC10A .> UC10D : <<include>>
UC10A .> UC10E : <<include>>
UC10A .> UC10F : <<include>>
UC10B .> UC10G : <<include>>
UC10D .> UC10G : <<include>>
UC10E .> UC10G : <<include>>
UC10F .> UC10G : <<include>>
@enduml
```

## UC11 — Xem Analytics toàn hệ thống

```plantuml
@startuml
left to right direction
actor "User / VISITOR" as Visitor
actor ADMIN
actor "Analytics Service" as AnalyticsService
rectangle "Multitional Translator — Analytics" {
  usecase "Phát sinh usage event" as UC11A
  usecase "Ghi nhận usage event" as UC11B
  usecase "Xem Analytics dashboard" as UC11C
  usecase "Lọc theo khoảng thời gian" as UC11D
  usecase "Xem tổng sự kiện" as UC11E
  usecase "Xem thống kê theo ngày" as UC11F
  usecase "Xem top POI" as UC11G
}
Visitor --> UC11A
ADMIN --> UC11C
UC11A .> UC11B : <<include>>
AnalyticsService --> UC11B
AnalyticsService --> UC11C
UC11C .> UC11E : <<include>>
UC11C .> UC11F : <<include>>
UC11C .> UC11G : <<include>>
UC11D .> UC11C : <<extend>>
@enduml
```

## UC12 — Tra cứu Audit Log

```plantuml
@startuml
left to right direction
actor SUPER_ADMIN
actor "Audit Service" as AuditService
rectangle "Multitional Translator — Audit Log" {
  usecase "Tra cứu Audit Log" as UC12A
  usecase "Lọc theo action / actor /\nresource / result" as UC12B
  usecase "Phân trang kết quả" as UC12C
  usecase "Xem chi tiết sự kiện" as UC12D
}
SUPER_ADMIN --> UC12A
UC12A .> UC12B : <<extend>>
UC12A .> UC12C : <<include>>
UC12A .> UC12D : <<extend>>
AuditService --> UC12A
@enduml
```

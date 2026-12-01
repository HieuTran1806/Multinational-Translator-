# Activity Diagrams — Multitional Translator

Tài liệu gồm 12 Activity Diagram tương ứng với 12 Use Case chính thức trong [USE_CASES.md](USE_CASES.md). Mỗi sơ đồ mô tả luồng chính và các nhánh thay thế/lỗi quan trọng ở mức nghiệp vụ.

Các sơ đồ không bổ sung chức năng ngoài phạm vi đã được xác định. Seller, Payment/Order, Dynamic RBAC và offline workflow không thuộc tài liệu này.

## UC01 — Chọn và chuyển đổi ngôn ngữ

```plantuml
@startuml
title UC01 — Chọn và chuyển đổi ngôn ngữ
start
:User mở Language Selector;
:LanguageProvider gọi API lấy danh sách languages;
if (API thành công?) then (Có)
  :Backend trả danh sách language enabled;
  :Hiển thị các lựa chọn;
  :User chọn language code;
  :Cập nhật LanguageContext;
  if (localStorage khả dụng?) then (Có)
    :Lưu tm.lang;
  else (Không)
    :Chỉ giữ lựa chọn trong phiên hiện tại;
  endif
  :Tải nội dung theo language code mới;
  if (Có bản dịch yêu cầu?) then (Có)
    :Hiển thị nội dung theo ngôn ngữ yêu cầu;
  else (Không)
    :Fallback sang vi, sau đó language code đầu tiên;
    :Hiển thị nội dung fallback;
  endif
else (Không)
  :Giữ ngôn ngữ hiện tại;
  :Hiển thị khả năng retry;
endif
stop
@enduml
```

## UC02 — Kích hoạt quyền truy cập bằng QR

```plantuml
@startuml
title UC02 — Kích hoạt quyền truy cập bằng QR
start
:User mở Web User;
if (Đã có grant lưu trên thiết bị?) then (Có)
  :Gọi API kiểm tra grant hiện tại;
  if (Grant còn hạn, chưa revoke và đúng thiết bị?) then (Có)
    :Khôi phục phiên VISITOR;
    stop
  else (Không)
    :Xóa / vô hiệu phiên không hợp lệ;
  endif
endif
:User quét QR, nhập token hoặc mở activation link;
:Frontend trích xuất qrToken;
:Tạo / lấy deviceId;
:Gửi yêu cầu redeem;
:Backend hash token và xác minh QR + Access Package;
if (QR hợp lệ, chưa dùng/revoke và package active?) then (Có)
  :Đánh dấu QR REDEEMED nguyên tử;
  :Tạo Access Grant gắn với device hash và expiresAt;
  :Trả access token một lần;
  :Frontend lưu grant;
  :Chuyển User tới trang khám phá;
else (Không)
  :Từ chối redeem;
  :Trả lỗi phù hợp;
  stop
endif
if (Có request đồng thời redeem cùng QR?) then (Có)
  :Chỉ một request được phép tạo grant;
  :Request còn lại nhận lỗi QR đã sử dụng;
endif
stop
@enduml
```

## UC03 — Khám phá bản đồ và danh sách POI

```plantuml
@startuml
title UC03 — Khám phá bản đồ và danh sách POI
start
:User truy cập trang khám phá;
:RequireAccess kiểm tra grant;
if (Grant hợp lệ?) then (Có)
  :Gọi API lấy POI PUBLISHED chưa soft-delete;
  if (API thành công?) then (Có)
    if (Có POI?) then (Có)
      :Hiển thị marker trên bản đồ;
      :Hiển thị danh sách POI;
      while (User tiếp tục khám phá?) is (Có)
        if (User nhập từ khóa?) then (Có)
          :Lọc danh sách đã tải ở client;
        endif
        if (User đổi ngôn ngữ?) then (Có)
          :Tải lại POI theo language code mới;
        endif
        if (User chọn POI?) then (Có)
          :Mở UC04 — Xem chi tiết POI;
          break
        endif
      endwhile (Không)
    else (Không)
      :Hiển thị trạng thái không có POI;
    endif
  else (Không)
    :Hiển thị lỗi và cho phép retry;
  endif
else (Không)
  :Kết thúc phiên truy cập;
  :Yêu cầu kích hoạt QR;
endif
stop
@enduml
```

## UC04 — Xem chi tiết POI

```plantuml
@startuml
title UC04 — Xem chi tiết POI
start
:User chọn POI từ bản đồ hoặc danh sách;
:Frontend yêu cầu chi tiết POI theo ID và language;
:Backend xác minh visitor grant;
if (Grant hợp lệ?) then (Có)
  :Truy vấn POI công khai và bản dịch phù hợp;
  if (POI tồn tại, PUBLISHED và chưa soft-delete?) then (Có)
    :Trả thông tin chi tiết POI;
    :Hiển thị tên, mô tả và thông tin vị trí;
    if (Có hình ảnh?) then (Có)
      :Hiển thị hình ảnh POI;
    endif
    if (Có audio khả dụng?) then (Có)
      :Hiển thị lựa chọn audio;
      :User có thể tiếp tục UC05;
    endif
  else (Không)
    :Hiển thị không tìm thấy POI;
  endif
else (Không)
  :Từ chối truy cập;
  :Yêu cầu kích hoạt lại QR;
endif
stop
@enduml
```

## UC05 — Phát audio thuyết minh POI

```plantuml
@startuml
title UC05 — Phát audio thuyết minh POI
start
:User chọn phát audio tại POI;
:Frontend xác định audio theo ngôn ngữ hiện tại;
if (Có audio phù hợp?) then (Có)
  :Tải / mở audio;
  if (Audio tải thành công?) then (Có)
    :Bắt đầu phát audio;
    :Gửi usage event audio_play;
    while (Audio đang phát?) is (Có)
      if (User tạm dừng?) then (Có)
        :Tạm dừng audio;
      elseif (User tiếp tục?) then (Có)
        :Tiếp tục phát audio;
      elseif (User dừng hoặc audio kết thúc?) then (Có)
        break
      endif
    endwhile (Không)
    :Kết thúc phát audio;
  else (Không)
    :Hiển thị lỗi tải/phát và cho phép thử lại;
  endif
else (Không)
  :Thông báo không có audio cho lựa chọn hiện tại;
endif
stop
@enduml
```

## UC06 — Đăng nhập và kết thúc phiên quản trị

```plantuml
@startuml
title UC06 — Đăng nhập và kết thúc phiên quản trị
start
:Admin hoặc Super Admin mở trang đăng nhập;
:Nhập username và password;
:Gửi yêu cầu đăng nhập;
:Backend xác minh thông tin và trạng thái account;
if (Thông tin hợp lệ, account enabled và chưa soft-delete?) then (Có)
  :Tạo phiên quản trị;
  :Trả thông tin phiên và role;
  :Điều hướng tới khu vực quản trị được phép;
  while (Phiên còn hoạt động?) is (Có)
    if (Người dùng chọn đăng xuất?) then (Có)
      :Gửi yêu cầu kết thúc phiên;
      :Backend vô hiệu phiên;
      :Xóa thông tin phiên phía client;
      break
    endif
  endwhile (Không)
  :Phiên hết hạn hoặc bị vô hiệu;
  :Yêu cầu đăng nhập lại;
else (Không)
  :Từ chối đăng nhập;
  :Hiển thị lỗi xác thực / trạng thái tài khoản;
endif
stop
@enduml
```

## UC07 — Quản lý POI và bản dịch

```plantuml
@startuml
title UC07 — Quản lý POI và bản dịch
start
:ADMIN mở trang quản lý POI;
:Backend xác minh quyền ADMIN;
if (ADMIN có phiên hợp lệ?) then (Có)
  :Tải danh sách POI;
  repeat
    :ADMIN chọn thao tác;
    if (Tạo POI?) then (Có)
      :Nhập thông tin POI;
      :Validate dữ liệu;
      if (Dữ liệu hợp lệ?) then (Có)
        :Tạo POI;
      else (Không)
        :Hiển thị lỗi validation;
      endif
    elseif (Cập nhật POI?) then (Có)
      :Chọn POI và chỉnh sửa;
      :Validate dữ liệu;
      if (Dữ liệu hợp lệ?) then (Có)
        :Lưu thay đổi POI;
      else (Không)
        :Hiển thị lỗi validation;
      endif
    elseif (Quản lý bản dịch?) then (Có)
      :Chọn ngôn ngữ và nhập nội dung dịch;
      :Validate và lưu bản dịch;
    elseif (Thay đổi trạng thái xuất bản?) then (Có)
      :Xuất bản hoặc gỡ xuất bản POI;
    else (Tra cứu)
      :Tìm kiếm / xem thông tin POI;
    endif
    :Cập nhật danh sách và trạng thái hiển thị;
  repeat while (ADMIN tiếp tục quản lý?) is (Có)
else (Không)
  :Từ chối truy cập;
endif
stop
@enduml
```

## UC08 — Quản lý hình ảnh, audio và tạo TTS

```plantuml
@startuml
title UC08 — Quản lý hình ảnh, audio và tạo TTS
start
:ADMIN mở chức năng quản lý media của POI;
:Backend xác minh quyền ADMIN;
if (Phiên ADMIN hợp lệ?) then (Có)
  :Chọn POI;
  if (Quản lý hình ảnh?) then (Có)
    :Tải lên / cập nhật / xóa hình ảnh;
    :Backend kiểm tra và lưu media;
  endif
  if (Quản lý audio có sẵn?) then (Có)
    :Tải lên / cập nhật / xóa audio;
    :Backend lưu thông tin audio;
  endif
  if (Yêu cầu tạo TTS?) then (Có)
    :ADMIN nhập nội dung và chọn ngôn ngữ/giọng;
    :Validate yêu cầu TTS;
    if (Yêu cầu hợp lệ?) then (Có)
      :Tạo TTS job;
      :TTS Worker nhận và xử lý job;
      if (Google Cloud TTS được cấu hình và gọi thành công?) then (Có)
        :Nhận audio được tổng hợp;
        :Lưu audio và cập nhật job;
      else (Không)
        :Đánh dấu job lỗi / chờ xử lý theo trạng thái thực tế;
      endif
    else (Không)
      :Hiển thị lỗi validation;
    endif
  endif
  :Làm mới danh sách media và trạng thái job;
else (Không)
  :Từ chối truy cập;
endif
stop
@enduml
```

## UC09 — Quản lý QR truy cập

```plantuml
@startuml
title UC09 — Quản lý QR truy cập
start
:ADMIN mở trang quản lý QR;
:Backend xác minh quyền ADMIN;
if (Phiên ADMIN hợp lệ?) then (Có)
  :Tải danh sách QR và trạng thái;
  if (ADMIN chọn phát hành QR?) then (Có)
    :Chọn Access Package hoặc dùng package mặc định;
    :Gửi yêu cầu phát hành;
    :Backend xác minh package active;
    if (Package hợp lệ?) then (Có)
      :Tạo QR token và chỉ lưu token hash;
      :Trả token / activation URL;
      :Ghi Audit event QR_ISSUE;
    else (Không)
      :Từ chối phát hành;
    endif
  elseif (ADMIN chọn thu hồi QR?) then (Có)
    :Chọn QR cần thu hồi;
    :Backend kiểm tra trạng thái QR;
    if (QR tồn tại và có thể thu hồi?) then (Có)
      :Chuyển QR sang REVOKED;
      if (QR đã được redeem?) then (Có)
        :Thu hồi grant liên quan;
      endif
      :Ghi Audit event QR_REVOKE;
    else (Không)
      :Trả lỗi hoặc giữ nguyên trạng thái;
    endif
  else (Tra cứu)
    :Lọc / phân trang danh sách QR;
  endif
  :Cập nhật danh sách QR;
else (Không)
  :Từ chối truy cập;
endif
stop
@enduml
```

## UC10 — Quản lý tài khoản Admin

```plantuml
@startuml
title UC10 — Quản lý tài khoản Admin
start
:SUPER_ADMIN mở trang quản lý tài khoản;
:Backend xác minh SUPER_ADMIN;
if (Phiên SUPER_ADMIN hợp lệ?) then (Có)
  :Tải danh sách tài khoản ADMIN;
  repeat
    :SUPER_ADMIN chọn thao tác;
    if (Tạo tài khoản?) then (Có)
      :Nhập username, password và displayName;
      :Validate dữ liệu và kiểm tra username;
      if (Dữ liệu hợp lệ và username chưa tồn tại?) then (Có)
        :Hash password và tạo account role ADMIN;
        :Ghi Audit ADMIN_CREATE;
      else (Không)
        :Trả lỗi validation hoặc username trùng;
      endif
    elseif (Cập nhật?) then (Có)
      :Chọn ADMIN và cập nhật displayName/enabled;
      :Lưu thay đổi;
      :Ghi Audit ADMIN_UPDATE;
    elseif (Reset mật khẩu?) then (Có)
      :Nhập mật khẩu mới;
      :Validate và hash mật khẩu;
      :Cập nhật password hash;
      :Ghi Audit ADMIN_RESET_PASSWORD;
    elseif (Xóa mềm?) then (Có)
      :Chọn tài khoản ADMIN;
      if (Có phải tự xóa chính mình?) then (Có)
        :Từ chối thao tác;
      else (Không)
        :Đặt deleted_at và deleted_by;
        :Giữ lịch sử tài khoản;
        :Ghi Audit ADMIN_DELETE;
      endif
    else (Tra cứu)
      :Tìm kiếm / xem chi tiết ADMIN;
    endif
    :Làm mới danh sách tài khoản;
  repeat while (SUPER_ADMIN tiếp tục quản lý?) is (Có)
else (Không)
  :Từ chối truy cập;
endif
stop
@enduml
```

## UC11 — Xem Analytics toàn hệ thống

```plantuml
@startuml
title UC11 — Xem Analytics toàn hệ thống
start
fork
  :User redeem QR thành công;
  :Gửi usage event session_start;
fork again
  :User mở chi tiết POI;
  :Gửi usage event poi_view;
fork again
  :User bắt đầu phát audio;
  :Gửi usage event audio_play;
end fork
:Backend xác minh VISITOR grant;
if (Grant hợp lệ và event type hợp lệ?) then (Có)
  :Lấy grantId từ authenticated principal;
  if (eventId đã được ghi nhận?) then (Có)
    :Bỏ qua event retry trùng;
  else (Không)
    :Lưu raw usage event;
  endif
else (Không)
  :Từ chối ghi usage event;
endif
:ADMIN mở Analytics dashboard;
:Backend xác minh role ADMIN;
if (Role ADMIN hợp lệ?) then (Có)
  :Nhận from/to hoặc dùng mặc định 30 ngày;
  if (from nhỏ hơn to?) then (Có)
    :Tổng hợp totals, daily counts và top 10 POIs;
    :Trả summary và generatedAt;
    :Hiển thị dashboard;
  else (Không)
    :Trả lỗi khoảng thời gian không hợp lệ;
  endif
else (Không)
  :Từ chối truy cập dashboard;
endif
stop
@enduml
```

## UC12 — Tra cứu Audit Log

```plantuml
@startuml
title UC12 — Tra cứu Audit Log
start
:SUPER_ADMIN mở trang Audit Log;
:Frontend gửi page, size và filter tùy chọn;
:Backend xác minh SUPER_ADMIN;
if (Phiên và quyền hợp lệ?) then (Có)
  :Chuẩn hóa filter;
  :Truy vấn Audit Log theo điều kiện;
  :Sắp xếp bản ghi mới nhất trước;
  :Trả dữ liệu phân trang;
  if (Có bản ghi phù hợp?) then (Có)
    :Hiển thị thời gian, actor, action, resource, result và detail;
  else (Không)
    :Hiển thị trạng thái rỗng;
  endif
  while (SUPER_ADMIN thay đổi filter hoặc trang?) is (Có)
    :Gửi lại yêu cầu tra cứu;
    :Trả và hiển thị kết quả mới;
  endwhile (Không)
else (Không)
  :Từ chối truy cập;
endif
stop
@enduml
```

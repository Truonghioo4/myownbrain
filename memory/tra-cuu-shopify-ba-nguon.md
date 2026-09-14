---
name: tra-cuu-shopify-ba-nguon
description: "Khi tra cứu bất cứ thứ gì về Shopify, phải kết hợp plugin shopify-ai-toolkit trong máy + docs chính thức shopify.dev + community"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 3bc49e1e-962b-44f4-b75c-535d73c09919
  modified: 2026-09-14T02:10:23.008Z
---

Mọi câu hỏi về Shopify (Admin/Storefront API, Liquid, extension, Functions, App Store, CLI) phải
tra bằng **cả ba nguồn**, không trả lời từ trí nhớ:

1. **Plugin `shopify-ai-toolkit` đã cài sẵn trong máy** (user scope, v1.8.2) — các skill tiền tố
   `shopify-plugin:` như `shopify-admin`, `shopify-dev`, `shopify-liquid`, `shopify-functions`,
   `shopify-polaris-*`, `shopify-use-shopify-cli`. Đi trước vì nó bám bản API hiện hành.
2. **Docs chính thức `shopify.dev`** — chốt phiên bản API, tên field, deprecation.
3. **Community** (community.shopify.dev, forum, changelog, GitHub issue) — bẫy thực tế và chỗ
   người khác đã vấp mà docs không nói.

**Vì sao:** Shopify đổi API theo quý. Trả lời từ trí nhớ cho ra tên field và mutation nghe rất hợp
lý nhưng đã bị bỏ từ lâu. Một nguồn đơn lẻ cũng không đủ: docs không ghi bẫy, community có thể
lỗi thời, plugin không phủ hết mọi ngóc ngách.

**Áp dụng thế nào:** Trước khi viết dòng code Shopify hoặc trả lời câu hỏi Shopify nào, gọi skill
`shopify-plugin:*` khớp chủ đề trước, rồi đối chiếu `shopify.dev`, rồi tra community cho phần còn
chưa chắc. Dẫn nguồn khi trả lời. Cùng tinh thần đòi chứng thật thay vì thứ đúng định dạng ở
[[L-1789026578-doi-chung-am-khi-verify]].

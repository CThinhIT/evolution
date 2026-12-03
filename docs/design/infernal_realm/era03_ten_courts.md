# Địa Ngục · Thời 03 – Thập Điện (Ten Courts)

Trạng thái: **Concept v1, đã vào game.** Cái bóng của Thời Trung Cổ ở Hạ Giới. Quy tắc phong cách chung: `realm_overview.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/infernal_realm/art/era03/`

## 1. Không khí và bảng màu

Âm Phủ có triều đình: mười điện xét xử trên vách đá đen, mái cong lợp ngói đỏ sẫm, đèn lồng đỏ, cân công lý và gông xiềng. Quân là quỷ sứ khoác giáp đen như hiệp sĩ trần gian, Mã Diện bắn cung, Phán Quan cầm sổ sinh tử. Diêm Vương hiện thân làm siêu lính.

| Nhóm | Sáng | Tối |
|---|---|---|
| Giáp đen sắt rèn | `#4A4550` | `#2E2A33` |
| Sắt xích, sắt gông | `#8E8A94` | `#5E5A66` |
| Ngói, sơn son điện | `#8A3A2E` | `#5E261E` (không dùng đỏ tươi) |
| Vàng triều phục | `#D9A441` | `#9E7226` |
| Da quỷ sứ (xanh tro) | `#6E7A78` | `#4E5856` |
| Xương, sừng | `#F2E7CF` | `#CDBB96` |
| Hồn ma | `#E9E2FF` | `#B9A8E8` |
| Lửa | `#FF8A2B` (lõi `#FFD27A`) | `#E2401E` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số giống Thời 03 của Hạ Giới để trận chính có cùng nhịp. Kỹ năng mang chất Âm Phủ.

| ID | Tên | Vai trò | Bộ animation · mẫu Hạ Giới | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `chain_bailiff` | Chain Bailiff · Quỷ Sứ Xích Sắt | Cận chiến | `biped_swing` · steel_swordsman | 200 | 440 | 50 | 24 | 46 | 1,0 | 34 |
| `horse_face_archer` | Horse-Face Archer · Mã Diện Cung Thủ | Đánh xa | `biped_bow` · longbowman | 260 | 230 | 38 | 8 | 50 | 0,8 | 240 |
| `bone_steed_knight` | Bone Steed Knight · Kỵ Sĩ Ngựa Xương | Đột kích | `cavalry` · lance_knight | 360 | 520 | 60 | 22 | 100 | 0,9 | 44 |
| `judge_scribe` | Judge Scribe · Phán Quan | Hỗ trợ | `biped_cast` · bell_monk | 300 | 260 | 22 | 10 | 42 | 0,7 | 150 |
| `stone_dharmapala` | Stone Dharmapala · Hộ Pháp Đá | Đỡ đòn | `biped_shield` · bulwark_knight | 560 | 1500 | 52 | 50 | 30 | 0,6 | 44 |
| `yama_king` | Yama King · Diêm Vương Hiện Thân | **Siêu lính** | `colossus` · bronze_colossus (Thời 02) | 2600 | 4200 | 150 | 46 | 16 | 0,3 | 70 |

- **Quỷ Sứ Xích Sắt:** quỷ sứ da xanh tro, mũ trụ đen có sừng, giáp đen, một tay vung chùy gai buộc xích. Màu phe: khăn choàng, đai, tua mũ. *Gông Xiềng (Shackle Blow):* mỗi đòn thứ 3 bỏ qua phòng thủ.
- **Mã Diện Cung Thủ:** đầu ngựa xương, áo giáp lá, cung dài sừng. Màu phe: khăn, vạt áo, quấn cung. *Tên Lửa Ma (Ghostfire Volley):* mỗi phát thứ 3 là lửa ma, nổ lan 50.
- **Kỵ Sĩ Ngựa Xương:** quỷ sứ giáp đen cưỡi ngựa xương có bờm lửa ma, cầm thương móc. Màu phe: vải khoác ngựa, cờ đuôi nheo, chùm lông mũ. *Thương Câu Hồn (Soul Hook Lance):* đòn đâm đầu tiên ×2,2, choáng 1 giây, hồi cho kỵ sĩ 30% sát thương đòn đó; nạp lại sau 3 giây không đánh.
- **Phán Quan:** quan âm phủ mặt đỏ sẫm, mũ cánh chuồn, tay cầm bút lông và sổ sinh tử phát sáng. Màu phe: đai, dải mũ, bìa sổ. *Sổ Sinh Tử (Book of Life and Death):* mỗi 5 giây hồi 18 máu và gỡ choáng, cháy cho đồng minh trong bán kính 150.
- **Hộ Pháp Đá:** tượng hộ pháp đá xám sống dậy, mặt dữ, khiên đá chạm mặt quỷ, chày đá. Màu phe: khăn quàng, đai, dải trên khiên. *Giáp Đá Gai (Spiked Stone):* phản 30% sát thương cận chiến.
- **Diêm Vương Hiện Thân:** Diêm Vương khổng lồ mặc long bào đen viền vàng, mũ miện có rèm ngọc, vầng lửa sau đầu, tay cầm ấn phán quyết. Màu phe: dải đai, rèm mũ, cờ lệnh. *Ấn Phán Quyết (Seal of Judgment):* đòn vào căn cứ ×2. *Hỏa Lệnh (Fire Writ):* mỗi 3 giây phóng 3 ngọn lửa ma vào 3 lính địch trong 340 phía trước, mỗi ngọn 36 sát thương.

## 3. Nhà, súng/pháo và kỹ năng thời đại

| Thành phần | Thiết kế | Thông số |
|---|---|---|
| Nhà – **Điện Phán Quan** | Điện gỗ đen mái cong hai tầng, ngói đỏ sẫm, bậc đá, cân công lý bằng đồng trên nóc, đèn lồng, cột cờ màu phe. Tầng thêm: hành lang gỗ có lan can và đèn lồng. | Máu 2.560 |
| **Nỏ Xích** (Chain Crossbow) · mẫu turret_arbalest | Nỏ liên hoàn bằng gỗ đen gắn đầu quỷ, bắn nhanh. | 420 vàng · 34 · 0,7 giây · tầm 520 |
| **Thương Phán Quyết** (Judgment Spear) · mẫu turret_ballista | Nỏ lớn bắn thương có xích, xuyên 3. | 620 vàng · 110 · 2,6 giây · tầm 640 · xuyên 3 |
| **Máy Ném Vạc Dầu** (Oil Trebuchet) · mẫu turret_trebuchet | Máy bắn đối trọng ném vạc dầu cháy. | 820 vàng · 160 · 5 giây · tầm 760 · nổ lan 110 |
| Kỹ năng – **Xích Phán Quyết** (Chains of Judgment) | Mười hai sợi xích sắt từ trời giáng xuống những lính địch đầu hàng: mỗi sợi 340 sát thương và trói (choáng) 1 giây. | Hồi 85 giây · tốn 1.000 KN |

Nền chiến trường `judgmentHalls`: dáng lâu đài của Thời 03 Hạ Giới, tô lại thành điện đen dưới trời đỏ sẫm.

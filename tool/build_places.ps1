<#
  Sinh assets/data/places_vn.json từ Wikidata + Wikimedia Commons.

  Dùng:  powershell -File tool/build_places.ps1 -WikidataJson <kết quả SPARQL> [-PerHub 14]
  (Kết quả SPARQL lấy bằng tool/wikidata_places.sparql.)

  - Gán mỗi địa danh vào điểm đến gần nhất (<= 70 km), giữ những nơi nổi tiếng nhất
    (nhiều bài Wikipedia nhất).
  - Lấy ảnh thu nhỏ + tác giả + giấy phép từ Commons (chậm, tôn trọng giới hạn).
  - Không có giá / giờ mở cửa / đánh giá: app hiển thị "chưa có thông tin".
#>
param([string]$WikidataJson, [string]$Out = "$PSScriptRoot\..\assets\data\places_vn.json", [int]$PerHub = 14)

$hubs = @(
  # Miền Bắc
  @('Hà Nội', 'north', 21.0285, 105.8542), @('Hạ Long', 'north', 20.9517, 107.0806),
  @('Cát Bà', 'north', 20.7270, 107.0480), @('Hải Phòng', 'north', 20.8449, 106.6881),
  @('Ninh Bình', 'north', 20.2506, 105.9745), @('Sa Pa', 'north', 22.3364, 103.8438, 60),
  @('Hà Giang', 'north', 22.8233, 104.9836, 100), @('Cao Bằng', 'north', 22.6657, 106.2570, 90),
  @('Lạng Sơn', 'north', 21.8537, 106.7615), @('Mộc Châu', 'north', 20.8475, 104.6386, 30),
  @('Tam Đảo', 'north', 21.4590, 105.6460), @('Điện Biên Phủ', 'north', 21.3860, 103.0230, 60),
  @('Bắc Ninh', 'north', 21.1861, 106.0763),
  # Miền Trung & Tây Nguyên
  @('Thanh Hóa', 'central', 19.8070, 105.7760), @('Vinh', 'central', 18.6796, 105.6813),
  @('Phong Nha', 'central', 17.5900, 106.2830), @('Huế', 'central', 16.4637, 107.5909),
  @('Đà Nẵng', 'central', 16.0544, 108.2022), @('Hội An', 'central', 15.8801, 108.3380),
  @('Quảng Ngãi', 'central', 15.1214, 108.8044), @('Quy Nhơn', 'central', 13.7829, 109.2196),
  @('Tuy Hòa', 'central', 13.0882, 109.0929), @('Nha Trang', 'central', 12.2388, 109.1967),
  @('Phan Rang', 'central', 11.5643, 108.9886), @('Đà Lạt', 'central', 11.9404, 108.4583),
  @('Buôn Ma Thuột', 'central', 12.6667, 108.0500), @('Pleiku', 'central', 13.9833, 108.0000),
  @('Kon Tum', 'central', 14.3545, 108.0076), @('Mũi Né', 'central', 10.9333, 108.1000),
  # Miền Nam
  @('TP. Hồ Chí Minh', 'south', 10.7769, 106.7009), @('Vũng Tàu', 'south', 10.3460, 107.0843),
  @('Tây Ninh', 'south', 11.3100, 106.0983), @('Cần Thơ', 'south', 10.0452, 105.7469),
  @('Bến Tre', 'south', 10.2433, 106.3756), @('Châu Đốc', 'south', 10.7000, 105.1167),
  @('Phú Quốc', 'south', 10.2899, 103.9840, 60), @('Hà Tiên', 'south', 10.3833, 104.4833),
  @('Côn Đảo', 'south', 8.6833, 106.6000, 60), @('Cà Mau', 'south', 9.1769, 105.1524, 80)
)

$cat = @{
  Q33506 = 'museum'; Q207694 = 'museum'; Q17431399 = 'museum'
  Q44539 = 'culture'; Q5393308 = 'culture'; Q199451 = 'culture'; Q160742 = 'culture'
  Q16970 = 'culture'; Q2977 = 'culture'; Q32815 = 'culture'; Q1370598 = 'culture'
  Q16560 = 'culture'; Q57831 = 'culture'; Q23413 = 'culture'; Q1081138 = 'culture'; Q839954 = 'culture'
  Q4989906 = 'culture'; Q570116 = 'culture'; Q12280 = 'culture'; Q174782 = 'culture'
  Q40080 = 'relax'
  Q34038 = 'nature'; Q23397 = 'nature'; Q8502 = 'nature'; Q46169 = 'nature'; Q23442 = 'nature'
  Q39594 = 'nature'; Q39816 = 'nature'; Q22698 = 'nature'; Q1107656 = 'nature'
  Q35509 = 'adventure'; Q133056 = 'adventure'; Q43501 = 'adventure'
  Q37654 = 'shopping'
}
# Ưu tiên khi một địa danh có nhiều loại.
$rank = @{ museum = 0; relax = 1; adventure = 2; nature = 3; shopping = 4; culture = 5 }

function Dist([double]$a1, [double]$o1, [double]$a2, [double]$o2) {
  $r = 6371; $d = [Math]::PI / 180
  $x = [Math]::Sin(($a2 - $a1) * $d / 2); $y = [Math]::Sin(($o2 - $o1) * $d / 2)
  $h = $x * $x + [Math]::Cos($a1 * $d) * [Math]::Cos($a2 * $d) * $y * $y
  2 * $r * [Math]::Asin([Math]::Sqrt($h))
}

# Địa điểm đã nhập tay (Đà Lạt, Hội An) để tránh trùng.
$curated = Select-String -Path "$PSScriptRoot\..\lib\data\sample_places.dart" -Pattern "lat: ([\d.]+), lng: ([\d.]+)" -AllMatches |
  ForEach-Object { $_.Matches } | ForEach-Object { , @([double]$_.Groups[1].Value, [double]$_.Groups[2].Value) }

$curatedNames = Select-String -Path "$PSScriptRoot\..\lib\data\sample_places.dart" -Pattern "name: '([^']+)'" -AllMatches |
  ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value.ToLower() }

$data = Get-Content $WikidataJson -Raw -Encoding UTF8 | ConvertFrom-Json
$items = @{}
foreach ($b in $data.results.bindings) {
  $qid = $b.item.value -replace '.*/', ''
  $type = $b.type.value -replace '.*/', ''
  $c = $cat[$type]
  if (-not $c) { continue }
  if (-not $items.ContainsKey($qid)) {
    if ($b.coord.value -notmatch 'Point\(([-\d.]+) ([-\d.]+)\)') { continue }
    # Chỉ giữ địa danh có tên tiếng Việt.
    $name = if ($b.vi) { $b.vi.value } else { $null }
    if (-not $name -or $name -match '^Q\d+$') { continue }
    $items[$qid] = [ordered]@{
      qid = $qid; name = $name; desc = $b.desc.value; lat = [double]$Matches[2]; lng = [double]$Matches[1]
      image = [uri]::UnescapeDataString(($b.image.value -replace '.*Special:FilePath/', ''))
      sitelinks = [int]$b.sitelinks.value; category = $c; bridge = ($type -eq 'Q12280')
    }
  } elseif ($rank[$c] -lt $rank[$items[$qid].category]) {
    $items[$qid].category = $c
  }
}
Write-Host "unique items: $($items.Count)"

# Gán vào điểm đến gần nhất.
$byHub = @{}
foreach ($it in $items.Values) {
  $best = $null; $bestD = 1e9; $bestR = 50
  foreach ($h in $hubs) { $d = Dist $it.lat $it.lng $h[2] $h[3]; if ($d -lt $bestD) { $bestD = $d; $best = $h[0]; $bestR = $(if ($h.Count -gt 4) { $h[4] } else { 50 }) } }
  if ($bestD -gt $bestR) { continue }  # bán kính riêng cho vùng núi / đảo
  # Cầu: chỉ giữ những cây cầu nổi tiếng (nhiều bài Wikipedia).
  if ($it.bridge -and $it.sitelinks -lt 10) { continue }
  if ($curatedNames -contains $it.name.ToLower()) { continue }
  $dup = $false
  foreach ($p in $curated) { if ((Dist $it.lat $it.lng $p[0] $p[1]) -lt 1.0) { $dup = $true; break } }
  if ($dup) { continue }
  if (-not $byHub.ContainsKey($best)) { $byHub[$best] = @() }
  $byHub[$best] += $it
}
$chosen = @()
foreach ($k in $byHub.Keys) { $chosen += ($byHub[$k] | Sort-Object -Property @{ e = { $_.sitelinks }; Descending = $true } | Select-Object -First $PerHub | ForEach-Object { $_.hub = $k; $_ }) }
Write-Host "chosen: $($chosen.Count) in $($byHub.Count) hubs"

# Ảnh: link thu nhỏ + tác giả + giấy phép từ Commons, 50 ảnh mỗi lần gọi.
$headers = @{ 'User-Agent' = 'TravelPlannerPrototype/1.0 (open data lookup)' }
$meta = @{}
$titles = $chosen | ForEach-Object { 'File:' + $_.image } | Sort-Object -Unique
for ($i = 0; $i -lt $titles.Count; $i += 50) {
  $batch = ($titles[$i..([Math]::Min($titles.Count, $i + 50) - 1)] | ForEach-Object { [uri]::EscapeDataString($_) }) -join '|'
  $url = "https://commons.wikimedia.org/w/api.php?action=query&format=json&prop=imageinfo&iiprop=url|extmetadata&iiurlwidth=640&titles=$batch"
  $r = Invoke-RestMethod -Uri $url -Headers $headers -TimeoutSec 60
  foreach ($p in $r.query.pages.PSObject.Properties.Value) {
    $ii = $p.imageinfo[0]; if (-not $ii) { continue }
    $artist = (($ii.extmetadata.Artist.value -replace '<[^>]+>', '') -replace '\s+', ' ').Trim()
    if ($artist.Length -gt 60) { $artist = $artist.Substring(0, 57) + '...' }
    $meta[($p.title -replace '^File:', '')] = [ordered]@{
      url = $ii.thumburl; author = $(if ($artist) { $artist } else { 'Không rõ tác giả' })
      license = $ii.extmetadata.LicenseShortName.value; licenseUrl = $ii.extmetadata.LicenseUrl.value
      source = $ii.descriptionurl
    }
  }
  Start-Sleep -Seconds 4
}

$places = foreach ($it in $chosen) {
  $m = $meta[$it.image -replace '_', ' ']
  if (-not $m) { $m = $meta[$it.image] }
  if (-not $m -or $m.license -notmatch 'CC|Public domain|PD') { continue }
  [ordered]@{
    id = 'wd-' + $it.qid; name = $it.name; city = $it.hub; category = $it.category
    description = $it.desc; lat = [Math]::Round($it.lat, 5); lng = [Math]::Round($it.lng, 5)
    popularity = $it.sitelinks; wikidata = 'https://www.wikidata.org/wiki/' + $it.qid; photo = $m
  }
}
$result = [ordered]@{
  generated = (Get-Date -Format 'yyyy-MM-dd'); source = 'Wikidata + Wikimedia Commons'
  hubs = @($hubs | ForEach-Object { [ordered]@{ name = $_[0]; region = $_[1]; lat = $_[2]; lng = $_[3] } })
  places = @($places)
}
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
[IO.File]::WriteAllText($Out, ($result | ConvertTo-Json -Depth 6), (New-Object Text.UTF8Encoding $false))
Write-Host "wrote $(@($places).Count) places -> $Out"

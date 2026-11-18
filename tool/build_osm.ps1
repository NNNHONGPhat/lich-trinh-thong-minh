<#
  Sinh assets/data/places_osm.json từ các file Overpass do tool/fetch_osm.ps1 tải về.
  Dùng:  powershell -ExecutionPolicy Bypass -File tool/build_osm.ps1 -InDir <thư mục tạm>

  Mỗi điểm đến giữ: 12 quán ăn, 8 quán cà phê, 5 chợ, 5 công viên — ưu tiên nơi có
  thông tin đầy đủ trên OpenStreetMap (địa chỉ, giờ mở cửa, loại món, liên hệ...).
  Bỏ chuỗi cửa hàng lớn (có thẻ brand) để giữ quán địa phương.
  OpenStreetMap không có điểm đánh giá: app KHÔNG ghi "ngon nhất".
  Dữ liệu © OpenStreetMap contributors (ODbL).
#>
param([string]$InDir, [string]$Out = "$PSScriptRoot\..\assets\data\places_osm.json")

$limits = @{ food = 12; cafe = 8; shopping = 5; park = 5 }
$chain = 'highlands|starbucks|kfc|lotteria|jollibee|pizza hut|mcdonald|domino|phúc long|phuc long|trung nguyên|trung nguyen|circle k|katinat|the coffee house|gong cha|texas chicken|burger king|popeyes|dairy queen|pizza 4p|cộng cà phê|cong caphe|starbuck|ministop|family ?mart|7-eleven|gs25'

function Dist([double]$a1, [double]$o1, [double]$a2, [double]$o2) {
  $d = [Math]::PI / 180
  $x = [Math]::Sin(($a2 - $a1) * $d / 2); $y = [Math]::Sin(($o2 - $o1) * $d / 2)
  $h = $x * $x + [Math]::Cos($a1 * $d) * [Math]::Cos($a2 * $d) * $y * $y
  2 * 6371000 * [Math]::Asin([Math]::Sqrt($h))
}

# Địa điểm đã có (nhập tay + Wikidata) để tránh trùng.
$existing = @()
$vn = Get-Content "$PSScriptRoot\..\assets\data\places_vn.json" -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($p in $vn.places) { $existing += , @($p.lat, $p.lng, $p.name.ToLower()) }
foreach ($m in (Select-String -Path "$PSScriptRoot\..\lib\data\sample_places.dart" -Pattern "name: '([^']+)'.*?lat: ([\d.]+), lng: ([\d.]+)" -AllMatches).Matches) {
  $existing += , @([double]$m.Groups[2].Value, [double]$m.Groups[3].Value, $m.Groups[1].Value.ToLower())
}

$all = @()
foreach ($h in $vn.hubs) {
  # Gộp 4 file (quán ăn, cà phê, chợ, công viên) của điểm đến.
  $els = @()
  foreach ($k in 'food', 'cafe', 'market', 'park') {
    $file = Join-Path $InDir ("{0}__{1}.json" -f ($h.name -replace '[^\p{L}\p{N}]+', '_'), $k)
    if (Test-Path $file) { $els += (Get-Content $file -Raw -Encoding UTF8 | ConvertFrom-Json).elements }
  }
  if ($els.Count -eq 0) { Write-Host "missing $($h.name)"; continue }
  $buckets = @{ food = @(); cafe = @(); shopping = @(); park = @() }
  $seenNames = @{}
  foreach ($e in $els) {
    $t = $e.tags
    $cat = if ($t.amenity -eq 'restaurant') { 'food' } elseif ($t.amenity -eq 'cafe') { 'cafe' }
           elseif ($t.amenity -eq 'marketplace') { 'shopping' } elseif ($t.leisure -eq 'park') { 'park' } else { $null }
    if (-not $cat) { continue }
    $name = if ($t.'name:vi') { $t.'name:vi' } else { $t.name }
    if (-not $name -or $name.Length -lt 3) { continue }
    if ($t.brand -or $t.'brand:wikidata' -or $name -match $chain) { continue }
    if ($cat -eq 'shopping' -and $name -match '(?i)siêu thị|supermarket|mart') { continue }
    $key = $name.ToLower()
    if ($seenNames.ContainsKey($key)) { continue }
    $lat = if ($e.lat) { $e.lat } else { $e.center.lat }
    $lng = if ($e.lon) { $e.lon } else { $e.center.lon }
    if (-not $lat) { continue }
    $dup = $false
    foreach ($x in $existing) { if ($x[2] -eq $key -or (Dist $lat $lng $x[0] $x[1]) -lt 80) { $dup = $true; break } }
    if ($dup) { continue }
    $seenNames[$key] = 1

    $street = @($t.'addr:housenumber', $t.'addr:street') | Where-Object { $_ }
    $address = if ($street.Count -gt 0) { (($street -join ' '), $h.name) -join ', ' } else { $null }
    $phone = if ($t.phone) { $t.phone } else { $t.'contact:phone' }
    $web = if ($t.website) { $t.website } elseif ($t.'contact:website') { $t.'contact:website' } else { $t.'contact:facebook' }
    $score = 0
    foreach ($v in @($t.opening_hours, $t.'addr:street', $t.'addr:housenumber', $t.cuisine, $phone, $web, $t.'name:en', $t.description)) { if ($v) { $score++ } }
    if ($t.wikidata) { $score += 3 }
    if ($cat -in 'park', 'shopping' -and $e.type -ne 'node') { $score += 2 }   # khu có diện tích thật

    $buckets[$cat] += [ordered]@{
      id = "osm-$($e.type.Substring(0,1))$($e.id)"; name = $name; city = $h.name; category = $cat
      lat = [Math]::Round([double]$lat, 5); lng = [Math]::Round([double]$lng, 5)
      address = $address; cuisine = $t.cuisine; opening_hours = $t.opening_hours
      phone = $phone; website = $web; osm = "https://www.openstreetmap.org/$($e.type)/$($e.id)"; score = $score
    }
  }
  $line = @()
  foreach ($c in $limits.Keys) {
    $pick = @($buckets[$c] | Sort-Object -Property @{ e = { $_.score }; Descending = $true }, @{ e = { $_.name } } | Select-Object -First $limits[$c])
    $all += $pick
    $line += "$c=$($pick.Count)"
  }
  Write-Host ("{0,-16} {1}" -f $h.name, ($line -join ' '))
}
$result = [ordered]@{
  generated = (Get-Date -Format 'yyyy-MM-dd'); source = 'OpenStreetMap'; license = 'ODbL - © OpenStreetMap contributors'
  places = @($all | ForEach-Object { $_.Remove('score'); $_ })
}
[IO.File]::WriteAllText($Out, ($result | ConvertTo-Json -Depth 5), (New-Object Text.UTF8Encoding $false))
Write-Host "wrote $($all.Count) places -> $Out"

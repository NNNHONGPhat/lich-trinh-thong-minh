<#
  Tải quán ăn, cà phê, chợ, công viên quanh từng điểm đến từ OpenStreetMap (Overpass API).
  Dùng:  powershell -ExecutionPolicy Bypass -File tool/fetch_osm.ps1 -OutDir <thư mục tạm>
  Mỗi điểm đến + loại địa điểm lưu một file; chạy lại sẽ bỏ qua file đã có.
  Dữ liệu © OpenStreetMap contributors, giấy phép ODbL.
#>
param([string]$OutDir, [int]$DelaySec = 5)

$hubs = (Get-Content "$PSScriptRoot\..\assets\data\places_vn.json" -Raw -Encoding UTF8 | ConvertFrom-Json).hubs
# Bán kính tìm (m): thành phố lớn hẹp lại, vùng du lịch rộng hơn.
$radius = @{ 'TP. Hồ Chí Minh' = 3000; 'Hà Nội' = 3000; 'Đà Nẵng' = 4000; 'Hải Phòng' = 4000; 'Cần Thơ' = 4000
  'Sa Pa' = 8000; 'Phong Nha' = 12000; 'Hà Giang' = 8000; 'Cát Bà' = 8000; 'Côn Đảo' = 10000; 'Phú Quốc' = 12000; 'Mộc Châu' = 8000 }
$kinds = [ordered]@{
  food = '["amenity"="restaurant"]'
  cafe = '["amenity"="cafe"]'
  market = '["amenity"="marketplace"]'
  park = '["leisure"="park"]'
}
$headers = @{ 'User-Agent' = 'TravelPlannerPrototype/1.0 (open data lookup)' }
# Các máy chủ Overpass công khai; máy này bận (502/504) thì thử máy khác.
$endpoints = @('https://maps.mail.ru/osm/tools/overpass/api/interpreter')
$ep = 0
New-Item -ItemType Directory -Force $OutDir | Out-Null

foreach ($h in $hubs) {
  $r = if ($radius.ContainsKey($h.name)) { $radius[$h.name] } else { 6000 }
  foreach ($k in $kinds.Keys) {
    $file = Join-Path $OutDir ("{0}__{1}.json" -f ($h.name -replace '[^\p{L}\p{N}]+', '_'), $k)
    if (Test-Path $file) { continue }
    # Giới hạn 300 kết quả mỗi loại để truy vấn nhẹ.
    $q = "[out:json][timeout:120];nwr$($kinds[$k])[`"name`"](around:$r,$($h.lat),$($h.lng));out center tags 300;"
    for ($try = 0; $try -lt 5; $try++) {
      $url = $endpoints[$ep % $endpoints.Count]
      try {
        $resp = Invoke-WebRequest -Uri $url -Method Post -Body @{ data = $q } -Headers $headers -TimeoutSec 200 -UseBasicParsing
        $text = [Text.Encoding]::UTF8.GetString($resp.RawContentStream.ToArray())
        [IO.File]::WriteAllText($file, $text, (New-Object Text.UTF8Encoding $false))
        Write-Host ("{0,-16} {1,-6} {2} elements" -f $h.name, $k, ([regex]::Matches($text, '"type":')).Count)
        break
      } catch {
        Write-Host ("{0,-16} {1,-6} ERR {2} ({3})" -f $h.name, $k, $_.Exception.Message, $url)
        $ep++
        Start-Sleep -Seconds 45
      }
    }
    Start-Sleep -Seconds $DelaySec
  }
}
Write-Host 'DONE'

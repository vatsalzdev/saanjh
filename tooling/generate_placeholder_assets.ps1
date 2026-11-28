# Generates the bundled, locally-drawn placeholder portraits and nostalgia cards.
# No network, no third-party package, no runtime fetch. Replace the portrait
# PNGs with consented real photos when they are available (see family/README.md).
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$familyDir = Join-Path $root 'assets/images/family'
$galleryDir = Join-Path $root 'assets/images/reminiscence'
New-Item -ItemType Directory -Force -Path $familyDir, $galleryDir | Out-Null

function Get-Color([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }

function Fill-Ellipse($graphics, [string]$hex, $x, $y, $w, $h) {
  $brush = New-Object System.Drawing.SolidBrush((Get-Color $hex))
  $graphics.FillEllipse($brush, [float]$x, [float]$y, [float]$w, [float]$h)
  $brush.Dispose()
}

function Fill-Rect($graphics, [string]$hex, $x, $y, $w, $h) {
  $brush = New-Object System.Drawing.SolidBrush((Get-Color $hex))
  $graphics.FillRectangle($brush, [float]$x, [float]$y, [float]$w, [float]$h)
  $brush.Dispose()
}

function Draw-Line($graphics, [string]$hex, $x1, $y1, $x2, $y2, [float]$width = 4) {
  $pen = New-Object System.Drawing.Pen((Get-Color $hex), $width)
  $graphics.DrawLine($pen, [float]$x1, [float]$y1, [float]$x2, [float]$y2)
  $pen.Dispose()
}

function Draw-Arc($graphics, [string]$hex, $x, $y, $w, $h, [int]$start, [int]$sweep, [float]$width = 4) {
  $pen = New-Object System.Drawing.Pen((Get-Color $hex), $width)
  $graphics.DrawArc($pen, [float]$x, [float]$y, [float]$w, [float]$h, $start, $sweep)
  $pen.Dispose()
}

function Save-Canvas($bitmap, [string]$path) {
  $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bitmap.Dispose()
}

function New-Canvas([string]$bg) {
  $bitmap = New-Object System.Drawing.Bitmap 512, 512
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $graphics.Clear((Get-Color $bg))
  return @{ Bitmap = $bitmap; Graphics = $graphics }
}

function Draw-Portrait([hashtable]$spec) {
  $canvas = New-Canvas $spec.Bg
  $g = $canvas.Graphics

  # Shoulders and neck.
  Fill-Ellipse $g $spec.Shirt 46 330 420 300
  Fill-Rect $g $spec.Skin 224 252 64 100

  # Hair behind the head; each role gets a distinct silhouette.
  switch ($spec.HairStyle) {
    'long' {
      Fill-Ellipse $g $spec.Hair 158 84 196 210
      Fill-Rect $g $spec.Hair 156 150 26 170
      Fill-Rect $g $spec.Hair 330 150 26 170
    }
    'bun' {
      Fill-Ellipse $g $spec.Hair 162 86 188 120
      Fill-Ellipse $g $spec.Hair 322 70 78 78
    }
    'gray' {
      Fill-Ellipse $g $spec.Hair 164 88 184 116
      Fill-Ellipse $g $spec.Hair 176 118 160 72
    }
    default {
      Fill-Ellipse $g $spec.Hair 164 84 184 112
    }
  }

  # Face and ears.
  Fill-Ellipse $g $spec.Skin 166 116 180 214
  Fill-Ellipse $g $spec.Skin 150 186 30 46
  Fill-Ellipse $g $spec.Skin 332 186 30 46

  # Fringe / side part so the five faces are not interchangeable.
  if ($spec.HairStyle -eq 'long') {
    Fill-Ellipse $g $spec.Hair 162 96 188 78
    Fill-Ellipse $g $spec.Hair 168 112 92 64
  } elseif ($spec.HairStyle -eq 'gray') {
    Fill-Ellipse $g $spec.Hair 170 104 172 56
  } else {
    Fill-Ellipse $g $spec.Hair 168 98 176 58
  }

  # Eyes, brows, nose and a calm smile.
  Fill-Ellipse $g '#1F2937' 212 202 18 22
  Fill-Ellipse $g '#1F2937' 282 202 18 22
  Draw-Line $g $spec.Hair 204 184 234 180 6
  Draw-Line $g $spec.Hair 278 180 308 184 6
  Draw-Line $g '#B97A57' 256 218 250 252 4
  Draw-Arc $g '#8B3A3A' 214 244 84 48 15 150 6

  if ($spec.Moustache) {
    Fill-Ellipse $g $spec.Hair 226 262 30 14
    Fill-Ellipse $g $spec.Hair 256 262 30 14
  }
  if ($spec.Glasses) {
    Draw-Line $g '#1F2937' 194 200 240 200 6
    Draw-Line $g '#1F2937' 272 200 318 200 6
    Draw-Line $g '#1F2937' 240 200 272 200 6
  }
  if ($spec.Bindi) {
    Fill-Ellipse $g '#DC2626' 250 160 12 12
  }

  Save-Canvas $canvas.Bitmap (Join-Path $familyDir ($spec.Name + '.png'))
}

$portraits = @(
  @{ Name = 'portrait_son'; Bg = '#DBEAFE'; Skin = '#E0AC82'; Hair = '#2F241D'; Shirt = '#1D4ED8'; HairStyle = 'short'; Moustache = $true; Glasses = $false; Bindi = $false },
  @{ Name = 'portrait_daughter'; Bg = '#FCE7F3'; Skin = '#D9A07A'; Hair = '#241812'; Shirt = '#DB2777'; HairStyle = 'long'; Moustache = $false; Glasses = $false; Bindi = $true },
  @{ Name = 'portrait_grandson'; Bg = '#DCFCE7'; Skin = '#C98C63'; Hair = '#1F1712'; Shirt = '#15803D'; HairStyle = 'short'; Moustache = $false; Glasses = $false; Bindi = $false },
  @{ Name = 'portrait_wife'; Bg = '#FEF3C7'; Skin = '#D7A27D'; Hair = '#8D8378'; Shirt = '#7C3AED'; HairStyle = 'bun'; Moustache = $false; Glasses = $true; Bindi = $true },
  @{ Name = 'portrait_husband'; Bg = '#E0E7FF'; Skin = '#C88E68'; Hair = '#9CA3AF'; Shirt = '#334155'; HairStyle = 'gray'; Moustache = $true; Glasses = $true; Bindi = $false }
)
foreach ($portrait in $portraits) { Draw-Portrait $portrait }

function Draw-Cinema {
  $canvas = New-Canvas '#FDE68A'
  $g = $canvas.Graphics
  Fill-Rect $g '#7F1D1D' 44 92 424 336
  Fill-Rect $g '#FCA5A5' 70 118 372 62
  Fill-Rect $g '#FFF7ED' 108 208 296 164
  Fill-Rect $g '#B91C1C' 44 374 424 54
  foreach ($x in 76, 124, 172, 220, 268, 316, 364, 412) {
    Fill-Ellipse $g '#FDE68A' $x 166 18 18
  }
  Fill-Rect $g '#1F2937' 118 374 276 18
  Draw-Arc $g '#B91C1C' 100 244 312 200 180 180 14
  Save-Canvas $canvas.Bitmap (Join-Path $galleryDir 'old_cinema.png')
}

function Draw-Car {
  $canvas = New-Canvas '#BFDBFE'
  $g = $canvas.Graphics
  Fill-Ellipse $g '#FDE68A' 380 70 82 82
  Fill-Rect $g '#4B5563' 0 362 512 150
  Fill-Rect $g '#D1D5DB' 190 388 28 12
  Fill-Rect $g '#D1D5DB' 320 388 28 12
  Fill-Rect $g '#FEF3C7' 86 266 340 104
  Fill-Ellipse $g '#FEF3C7' 104 244 116 100
  Fill-Ellipse $g '#FEF3C7' 292 244 116 100
  Fill-Rect $g '#93C5FD' 150 254 92 76
  Fill-Rect $g '#93C5FD' 270 254 92 76
  Fill-Ellipse $g '#1F2937' 134 348 66 66
  Fill-Ellipse $g '#1F2937' 312 348 66 66
  Fill-Ellipse $g '#D1D5DB' 152 366 30 30
  Fill-Ellipse $g '#D1D5DB' 330 366 30 30
  Fill-Rect $g '#DC2626' 86 308 340 14
  Save-Canvas $canvas.Bitmap (Join-Path $galleryDir 'classic_car.png')
}

function Draw-Garden {
  $canvas = New-Canvas '#DBEAFE'
  $g = $canvas.Graphics
  Fill-Rect $g '#86EFAC' 0 330 512 182
  Fill-Rect $g '#92400E' 72 190 24 150
  Fill-Ellipse $g '#166534' 14 112 140 140
  Fill-Ellipse $g '#15803D' 86 92 140 150
  Fill-Rect $g '#92400E' 404 210 20 130
  Fill-Ellipse $g '#166534' 350 130 140 140
  Fill-Rect $g '#A16207' 178 320 156 20
  Fill-Rect $g '#A16207' 190 340 18 76
  Fill-Rect $g '#A16207' 304 340 18 76
  foreach ($x in 58, 106, 154, 360, 412, 460) {
    Draw-Line $g '#15803D' $x 430 $x 372 5
    Fill-Ellipse $g '#F472B6' ($x - 12) 352 24 24
    Fill-Ellipse $g '#FDE68A' ($x - 4) 344 12 12
  }
  Save-Canvas $canvas.Bitmap (Join-Path $galleryDir 'garden.png')
}

function Draw-Food {
  $canvas = New-Canvas '#FEF3C7'
  $g = $canvas.Graphics
  Fill-Ellipse $g '#F3F4F6' 42 42 428 428
  Fill-Ellipse $g '#FFFFFF' 66 66 380 380
  Fill-Ellipse $g '#FDE68A' 112 116 132 132
  Fill-Ellipse $g '#FCD34D' 272 116 132 132
  Fill-Ellipse $g '#F8FAFC' 116 272 132 132
  Fill-Ellipse $g '#D97706' 276 274 128 126
  Fill-Ellipse $g '#22C55E' 288 286 104 100
  foreach ($x in 132, 168, 204) {
    Fill-Ellipse $g '#DC2626' $x 294 26 26
  }
  Save-Canvas $canvas.Bitmap (Join-Path $galleryDir 'traditional_food.png')
}

Draw-Cinema
Draw-Car
Draw-Garden
Draw-Food

Get-ChildItem $familyDir, $galleryDir -Filter *.png | Select-Object Name, Length

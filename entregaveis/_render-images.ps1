# Renderiza header.png e footer.png em 600px de largura
# Cor corporativa Grupo FAJ: #282C62 (extraida do logo oficial)

Add-Type -AssemblyName System.Drawing

$ROOT       = Split-Path $MyInvocation.MyCommand.Path -Parent
$LOGO_AZUL  = Join-Path $ROOT '..\assets\logo-grupo-faj-azul.png'
$LOGO_BRANC = Join-Path $ROOT '..\assets\logo-grupo-faj-branco.png'
$OUT_HEADER = Join-Path $ROOT 'header.png'
$OUT_FOOTER = Join-Path $ROOT 'footer.png'

$NAVY       = [System.Drawing.ColorTranslator]::FromHtml('#282C62')
$NAVY_DARK  = [System.Drawing.ColorTranslator]::FromHtml('#1C1F47')
$BG_LIGHT   = [System.Drawing.Color]::White
$TXT_LIGHT  = [System.Drawing.ColorTranslator]::FromHtml('#C9CCE0')
$TXT_MUTED  = [System.Drawing.ColorTranslator]::FromHtml('#8A8EB0')

function Crop-LogoTrim {
    param([string]$path)
    $orig = [System.Drawing.Image]::FromFile($path)
    $bmp  = New-Object System.Drawing.Bitmap $orig
    $orig.Dispose()

    $minX = $bmp.Width;  $maxX = 0
    $minY = $bmp.Height; $maxY = 0
    $step = 4
    for ($y = 0; $y -lt $bmp.Height; $y += $step) {
        for ($x = 0; $x -lt $bmp.Width; $x += $step) {
            $p = $bmp.GetPixel($x, $y)
            if ($p.A -gt 30) {
                $sum = [int]$p.R + [int]$p.G + [int]$p.B
                # branco proximo OR transparente nao conta
                if ($sum -lt 720) {
                    if ($x -lt $minX) { $minX = $x }
                    if ($x -gt $maxX) { $maxX = $x }
                    if ($y -lt $minY) { $minY = $y }
                    if ($y -gt $maxY) { $maxY = $y }
                }
            }
        }
    }
    $pad = 10
    $minX = [Math]::Max(0, $minX - $pad)
    $minY = [Math]::Max(0, $minY - $pad)
    $maxX = [Math]::Min($bmp.Width  - 1, $maxX + $pad)
    $maxY = [Math]::Min($bmp.Height - 1, $maxY + $pad)
    $rect = New-Object System.Drawing.Rectangle $minX, $minY, ($maxX - $minX), ($maxY - $minY)
    $cropped = $bmp.Clone($rect, $bmp.PixelFormat)
    $bmp.Dispose()
    return $cropped
}

function Resize-KeepRatio {
    param([System.Drawing.Bitmap]$src, [int]$targetW, [int]$targetH)
    $ratioSrc = $src.Width / $src.Height
    $ratioDst = $targetW / $targetH
    if ($ratioSrc -gt $ratioDst) {
        $w = $targetW
        $h = [int]($targetW / $ratioSrc)
    } else {
        $h = $targetH
        $w = [int]($targetH * $ratioSrc)
    }
    $dst = New-Object System.Drawing.Bitmap $w, $h
    $g = [System.Drawing.Graphics]::FromImage($dst)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality= [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $g.DrawImage($src, 0, 0, $w, $h)
    $g.Dispose()
    return $dst
}

# ================ HEADER ================
$W = 600
$H = 110
$header = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($header)
$g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

# fundo branco
$brushBg = New-Object System.Drawing.SolidBrush $BG_LIGHT
$g.FillRectangle($brushBg, 0, 0, $W, $H)

# linha inferior 4px navy
$brushLine = New-Object System.Drawing.SolidBrush $NAVY
$g.FillRectangle($brushLine, 0, ($H - 4), $W, 4)

# logo azul recortado e redimensionado
$logoAzul = Crop-LogoTrim -path $LOGO_AZUL
$logoR = Resize-KeepRatio -src $logoAzul -targetW 150 -targetH 70
$padX = 32
$padY = [int](($H - 4 - $logoR.Height) / 2)
$g.DrawImage($logoR, $padX, $padY, $logoR.Width, $logoR.Height)

$brushBg.Dispose()
$brushLine.Dispose()
$g.Dispose()
$logoAzul.Dispose()
$logoR.Dispose()
$header.Save($OUT_HEADER, [System.Drawing.Imaging.ImageFormat]::Png)
$header.Dispose()
Write-Output "OK header -> $OUT_HEADER"

# ================ FOOTER ================
$W = 600
$H = 130
$footer = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($footer)
$g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

# bloco principal navy
$brushNavy = New-Object System.Drawing.SolidBrush $NAVY
$g.FillRectangle($brushNavy, 0, 0, $W, ($H - 28))
# barra inferior navy escuro
$brushNavyDark = New-Object System.Drawing.SolidBrush $NAVY_DARK
$g.FillRectangle($brushNavyDark, 0, ($H - 28), $W, 28)

# textos
$fmt = New-Object System.Drawing.StringFormat
$fmt.Alignment     = [System.Drawing.StringAlignment]::Center
$fmt.LineAlignment = [System.Drawing.StringAlignment]::Center

$fontTitle = New-Object System.Drawing.Font 'Arial', 11, ([System.Drawing.FontStyle]::Bold)
$fontBody  = New-Object System.Drawing.Font 'Arial', 10, ([System.Drawing.FontStyle]::Regular)
$fontFoot  = New-Object System.Drawing.Font 'Arial',  9, ([System.Drawing.FontStyle]::Regular)

$brushWhite = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::White)
$brushSoft  = New-Object System.Drawing.SolidBrush $TXT_LIGHT
$brushMute  = New-Object System.Drawing.SolidBrush $TXT_MUTED

# Construir strings com acentuacao via codepoints Unicode (a salvo de qualquer codepage)
$ca = [char]0x00E7  # c-cedilha
$aa = [char]0x00E3  # a-til
$at = [char]0x00E1  # a-agudo
$et = [char]0x00E9  # e-agudo
$ot = [char]0x00F3  # o-agudo
$copy = [char]0x00A9
$bull = [char]0x00B7

$titulo  = "Sistema de Governan${ca}a  |  Grupo FAJ"
$linha1  = "Este ${et} um e-mail autom${at}tico gerado pelo Sistema de Governan${ca}a do Grupo FAJ."
$linha2  = "Por favor, n${aa}o responda a esta mensagem."
$copyTxt = "$copy Grupo FAJ  $bull  Todos os direitos reservados"

$rectTitle = New-Object System.Drawing.RectangleF 0, 18, $W, 18
$g.DrawString($titulo, $fontTitle, $brushWhite, $rectTitle, $fmt)

$rectBody = New-Object System.Drawing.RectangleF 32, 42, ($W - 64), 50
$g.DrawString("$linha1`n$linha2", $fontBody, $brushSoft, $rectBody, $fmt)

$rectFoot = New-Object System.Drawing.RectangleF 0, ($H - 28), $W, 28
$g.DrawString($copyTxt, $fontFoot, $brushMute, $rectFoot, $fmt)

$brushNavy.Dispose(); $brushNavyDark.Dispose()
$brushWhite.Dispose(); $brushSoft.Dispose(); $brushMute.Dispose()
$fontTitle.Dispose(); $fontBody.Dispose(); $fontFoot.Dispose()
$g.Dispose()
$footer.Save($OUT_FOOTER, [System.Drawing.Imaging.ImageFormat]::Png)
$footer.Dispose()
Write-Output "OK footer -> $OUT_FOOTER"

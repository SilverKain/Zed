# Пересобирает календарь курса («Календарь.md»: текущий месяц, прошлые — в «Архив/Календарь/ГГГГ-ММ Месяц.md»)
# по заметкам журнала, а в «!Главная.md» — раздел прогресса (таблицы и список тем со ссылками).
# Затем чинит ссылки во всех .md курса (fix-links.js): [[Имя]] → [Имя](<путь>), переехавшие пути пересчитывает.
# Курс — корень проекта (скрипт лежит в <проект>/.claude/skills/js-course/scripts/). Заметки текущего месяца — в корне,
# прошлые месяцы — в Архив/ГГГГ-ММ Месяц/, архив календаря — в Архив/Календарь/.
# В конце печатает «Сводку»: что повторять к дате -PlanFor (по умолчанию завтра), какая тема в рассказе,
# очередь рассказов, следующая новая тема и последний промах по каждой теме — чтобы не читать уроки целиком.
# Запуск из корня проекта: powershell -NoProfile -ExecutionPolicy Bypass -File ".claude/skills/js-course/scripts/update-calendar.ps1" [-Today yyyy-MM-dd] [-PlanFor yyyy-MM-dd]
param(
  [string]$CourseDir = (Join-Path $PSScriptRoot '..\..\..\..'),
  [string]$Today = (Get-Date -Format 'yyyy-MM-dd'),
  [string]$PlanFor = '',
  [string]$CalendarFile = 'Курс\Календарь.md'
)
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
# Вывод в UTF-8, иначе кириллица приходит кракозябрами
[Console]::OutputEncoding = $enc
$CourseDir = [IO.Path]::GetFullPath($CourseDir)
$archiveRoot = Join-Path $CourseDir 'Архив'
$lessonsDir = Join-Path $CourseDir 'Уроки'
if (-not [IO.Path]::IsPathRooted($CalendarFile)) { $CalendarFile = Join-Path $CourseDir $CalendarFile }
$outFile = [IO.Path]::GetFullPath($CalendarFile)
if (-not $outFile.EndsWith('.md')) { throw "Календарь должен быть .md: $outFile" }
$isMd = $true
if (-not (Test-Path $lessonsDir)) { throw "Не найдена папка уроков: $lessonsDir" }


function Clean([string]$s) {
  $s = $s.Trim()
  if ($s.Length -ge 2 -and (($s[0] -eq '"' -and $s[-1] -eq '"') -or ($s[0] -eq "'" -and $s[-1] -eq "'"))) { $s = $s.Substring(1, $s.Length - 2) }
  return $s
}

function Read-Frontmatter([string]$text) {
  $res = @{}
  $m = [regex]::Match($text, '^﻿?---\r?\n([\s\S]*?)\r?\n---')
  if (-not $m.Success) { return $res }
  $key = $null
  foreach ($line in ($m.Groups[1].Value -split '\r?\n')) {
    if ($key -and $line -match '^\s+-\s*(.*)$') {
      $item = Clean $Matches[1]
      if ($item) { $res[$key] = @($res[$key]) + $item }
      continue
    }
    if ($line -match '^([^\s:#-][^:]*):\s*(.*)$') {
      $key = $Matches[1].Trim()
      $val = $Matches[2].Trim()
      if ($val -match '^\[(.*)\]$') {
        $inner = $Matches[1].Trim()
        if ($inner) { $res[$key] = @($inner -split ',' | ForEach-Object { Clean $_ } | Where-Object { $_ }) } else { $res[$key] = @() }
      } elseif ($val -eq '') {
        $res[$key] = @()
      } else {
        $res[$key] = Clean $val
      }
    }
  }
  return $res
}

function To-List($v) {
  if ($null -eq $v) { return @() }
  if ($v -is [string]) { if ($v) { return @($v) } else { return @() } }
  return @($v)
}

$grades = @{ 'легко' = '🟢'; 'хорошо' = '🔵'; 'с трудом' = '🟡'; 'не вспомнил' = '🔴' }
$monthNames = @('', 'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь')
$monthShort = @('', 'янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек')
$monthIn = @('', 'январе', 'феврале', 'марте', 'апреле', 'мае', 'июне', 'июле', 'августе', 'сентябре', 'октябре', 'ноябре', 'декабре')
$dayShort = @('вс', 'пн', 'вт', 'ср', 'чт', 'пт', 'сб')

# --- Уроки: номер → имя файла, статусы ---
$lessons = @{}
$lessonFm = @{}
$statusCount = @{ 'новая' = 0; 'рассказ' = 0; 'на повторении' = 0; 'освоена' = 0 }
foreach ($f in Get-ChildItem $lessonsDir -Filter *.md) {
  $fm = Read-Frontmatter ([IO.File]::ReadAllText($f.FullName, $enc))
  $lessonFm[$f.BaseName] = $fm
  if ($fm['урок']) { $lessons[[string]$fm['урок']] = $f.BaseName }
  $st = [string]$fm['статус']
  if ($statusCount.ContainsKey($st)) { $statusCount[$st]++ }
}

# --- Журнал ---
$entries = @{}
$journalFiles = @(Get-ChildItem $CourseDir -Filter 'JS *.md')
if (Test-Path $archiveRoot) { $journalFiles += @(Get-ChildItem $archiveRoot -Filter 'JS *.md' -Recurse) }
if ($journalFiles.Count -gt 0) {
  # текущий месяц — в корне курса, прошлые — в Архив/ГГГГ-ММ Месяц/
  foreach ($f in $journalFiles) {
    if ($f.BaseName -notmatch '^JS (\d{4}-\d{2}-\d{2})$') { continue }
    $date = $Matches[1]
    $fm = Read-Frontmatter ([IO.File]::ReadAllText($f.FullName, $enc))
    $reviewed = @()
    foreach ($r in (To-List $fm['повторено'])) {
      $parts = ([string]$r).Trim() -split '\s+', 2
      $g = ''
      if ($parts.Count -gt 1) { $g = $parts[1].Trim() }
      $reviewed += [pscustomobject]@{ Num = $parts[0]; Grade = $g }
    }
    $entries[$date] = [pscustomobject]@{
      Date           = $date
      Note           = $f.BaseName
      Path           = $f.FullName
      Status         = [string]$fm['статус']
      Learned        = @(To-List $fm['изучено'])
      Reviewed       = $reviewed
      # рассказы 2 и 3 новой темы: элементы вида "3.1 2" (номер урока и номер рассказа)
      Told           = @(To-List $fm['рассказано'])
      PlannedTell    = @(To-List $fm['рассказ_в_плане'])
      PlannedNew     = @(To-List $fm['новая_тема'])
      PlannedReviews = @(To-List $fm['повторения_в_плане'])
      Summary        = [string](@(To-List $fm['итог']) -join ' ')
    }
  }
}

function Get-Kind($e) {
  if ($e.Learned.Count -gt 0 -or $e.Reviewed.Count -gt 0 -or $e.Told.Count -gt 0) { return 'done' }
  if ($e.Status -eq 'завершено') { return 'done' }
  if ($e.Status -eq 'пропущено') { return 'skipped' }
  if ($e.Date -lt $Today) { return 'skipped' }
  return 'plan'
}
function Get-Marks($e) {
  switch (Get-Kind $e) {
    'done' {
      $m = ''
      if ($e.Learned.Count -gt 0) { $m += '🆕' }
      if ($e.Told.Count -gt 0) { $m += '🗣️' }
      if ($e.Reviewed.Count -gt 0) { $m += '🔁' }
      if (-not $m) { $m = '✅' }
      return $m
    }
    'skipped' { return '⏭️' }
    default { return '📌' }
  }
}

# --- Диапазон месяцев ---
$allDates = @($entries.Keys) + $Today | Sort-Object
$start = [datetime]::ParseExact($allDates[0], 'yyyy-MM-dd', $null)
$end = [datetime]::ParseExact($allDates[-1], 'yyyy-MM-dd', $null)
$months = @()
# Сравниваем начала месяцев (без часов и миллисекунд), иначе 1-е число последнего месяца отсекалось
$cur = New-Object DateTime $start.Year, $start.Month, 1
$last = New-Object DateTime $end.Year, $end.Month, 1
while ($cur -le $last) { $months += $cur; $cur = $cur.AddMonths(1) }
# Свежие сверху: первый — текущий месяц (последний месяц с записями или сегодняшний), остальные уходят в архив
[array]::Reverse($months)

# --- Общая статистика ---
$doneEntries = @($entries.Values | Where-Object { (Get-Kind $_) -eq 'done' })
$totalReviews = 0; foreach ($e in $doneEntries) { $totalReviews += $e.Reviewed.Count }
$learnedTotal = $statusCount['рассказ'] + $statusCount['на повторении'] + $statusCount['освоена']

# Название темы без номера: «3.1 map, filter, reduce» → «map, filter, reduce»
function Lesson-Title([string]$num) {
  $num = $num.Trim()
  if ($lessons.ContainsKey($num)) { return ($lessons[$num] -replace ('^' + [regex]::Escape($num) + '\s*'), '') }
  return ''
}
# «3.1» → «3.1 map, filter, reduce» (обычный текст, без ссылки)
function Lesson-Name([string]$num) {
  $t = Lesson-Title $num
  if ($t) { return "$($num.Trim()) $t" }
  return $num.Trim()
}
# "3.1 2" → «рассказ 2/3 · 3.1 map, filter, reduce»
function Tell-Text([string]$item) {
  $p = $item.Trim() -split '\s+', 2
  $t = Lesson-Name $p[0]
  if ($p.Count -gt 1) { return "рассказ $($p[1])/3 · $t" }
  return $t
}


$sb = New-Object System.Text.StringBuilder
function Add([string]$s) { [void]$sb.Append($s + "`n") }

# Путь к файлу относительно папки календаря, для Markdown-ссылки <…>
function Rel-Path([string]$target, [string]$from = $script:relBase) {
  $base = New-Object Uri ($from.TrimEnd('\') + '\')
  $rel = $base.MakeRelativeUri((New-Object Uri $target)).ToString()
  return [Uri]::UnescapeDataString($rel)
}
# Значки дня для сетки в таблице: в превью эмодзи не ломают столбцы
function Md-Marks($e) {
  switch (Get-Kind $e) {
    'done' {
      $m = ''
      if ($e.Learned.Count -gt 0) { $m += '🆕' }
      if ($e.Told.Count -gt 0) { $m += '🗣️' }
      if ($e.Reviewed.Count -gt 0) { $m += '🔁' }
      if (-not $m) { $m = '✅' }
      return $m
    }
    'skipped' { return '⏭️' }
    default { return '📌' }
  }
}

if ($isMd) {
  # Прошлые месяцы — отдельными файлами в <папка календаря>/Архив/Календарь/
  $script:relBase = Split-Path $outFile -Parent
  $archiveDir = Join-Path $archiveRoot 'Календарь'
  $archiveLinks = @()
  $mainSb = $sb
  Add '# 📆 Календарь занятий'
  Add ''
  Add '[[Главная|🏠 Главная]] · [[Правила|📏 Правила]] · [[План курса|📋 План курса]] · [[Справочник|🗂 Справочник]]'
  Add ''
  Add '> Собирается скриптом из журнала после каждого занятия — правки вручную перезапишутся.'
  Add '> Здесь только текущий месяц, прошлые — в архиве внизу. Читать удобнее в превью: **Ctrl+Shift+V**.'
  Add ''
  Add '| Занятий | Изучено тем | Освоено | Повторений |'
  Add '| :-----: | :---------: | :-----: | :--------: |'
  Add "| $($doneEntries.Count) | $learnedTotal из $($lessons.Count) | $($statusCount['освоена']) | $totalReviews |"
  Add ''
  Add '🆕 новая тема · 🗣️ рассказ · 🔁 повторения · ✅ занятие без отметок · 📌 запланировано · ⏭️ пропущено · **[5]** сегодня'

  for ($mi = 0; $mi -lt $months.Count; $mi++) {
    $mon = $months[$mi]
    $y = $mon.Year; $mo = $mon.Month
    $monthEntries = @($entries.Values | Where-Object { $_.Date.StartsWith(('{0:D4}-{1:D2}' -f $y, $mo)) } | Sort-Object Date)
    $mDone = @($monthEntries | Where-Object { (Get-Kind $_) -eq 'done' })
    $mNew = 0; $mRev = 0
    foreach ($e in $mDone) { $mNew += $e.Learned.Count; $mRev += $e.Reviewed.Count }

    if ($mi -ge 1) {
      $sb = New-Object System.Text.StringBuilder
      $script:relBase = $archiveDir
      Add "# 📆 $($monthNames[$mo]) $y"
      Add ''
      Add '[[Календарь|📆 Календарь]] · [[Главная|🏠 Главная]]'
    } else {
      Add ''
      Add "## $($monthNames[$mo]) $y"
    }
    Add ''
    Add "занятий: $($mDone.Count) · новых тем: $mNew · повторений: $mRev"
    Add ''

    # Сетка месяца — таблица
    Add '| Пн | Вт | Ср | Чт | Пт | Сб | Вс |'
    Add '| -- | -- | -- | -- | -- | -- | -- |'
    $offset = ([int]$mon.DayOfWeek + 6) % 7
    $daysIn = [datetime]::DaysInMonth($y, $mo)
    $cells = @()
    for ($i = 0; $i -lt $offset; $i++) { $cells += '' }
    for ($d = 1; $d -le $daysIn; $d++) {
      $ds = '{0:D4}-{1:D2}-{2:D2}' -f $y, $mo, $d
      $c = "$d"
      if ($ds -eq $Today) { $c = "**[$d]**" }
      if ($entries.ContainsKey($ds)) { $c += ' ' + (Md-Marks $entries[$ds]) }
      $cells += $c
    }
    while ($cells.Count % 7 -ne 0) { $cells += '' }
    for ($i = 0; $i -lt $cells.Count; $i += 7) {
      Add ('| ' + ($cells[$i..($i + 6)] -join ' | ') + ' |')
    }

    if ($monthEntries.Count -eq 0) { Add ''; Add '_Занятий нет._' }
    Add ''
    foreach ($e in $monthEntries) {
      $dt = [datetime]::ParseExact($e.Date, 'yyyy-MM-dd', $null)
      $kind = Get-Kind $e
      switch ($kind) {
        'done' { $kt = "$(Md-Marks $e) занятие" }
        'skipped' { $kt = '⏭️ пропущено' }
        default { $kt = '📌 запланировано' }
      }
      Add "- **$($dt.Day) $($monthShort[$dt.Month]), $($dayShort[[int]$dt.DayOfWeek])** · $kt · [журнал](<$(Rel-Path $e.Path)>)"
      if ($kind -eq 'done') {
        $ln = @($e.Learned | Where-Object { $_ } | ForEach-Object { Lesson-Name $_ })
        if ($ln.Count -gt 0) { Add "  - изучено: $($ln -join ', ')" }
        $tl = @($e.Told | Where-Object { $_ } | ForEach-Object { Tell-Text $_ })
        if ($tl.Count -gt 0) { Add "  - рассказ: $($tl -join ', ')" }
        if ($e.Reviewed.Count -gt 0) {
          $parts = foreach ($r in $e.Reviewed) {
            $g = $grades[$r.Grade]
            if (-not $g) { $g = $r.Grade }
            ("$($r.Num) $g").Trim()
          }
          Add "  - повторено: $($parts -join ' · ')"
        }
      } else {
        $ln = @($e.PlannedNew | Where-Object { $_ } | ForEach-Object { Lesson-Name $_ })
        if ($ln.Count -gt 0) { Add "  - в плане новая: $($ln -join ', ')" }
        $tl = @($e.PlannedTell | Where-Object { $_ } | ForEach-Object { Tell-Text $_ })
        if ($tl.Count -gt 0) { Add "  - в плане рассказ: $($tl -join ', ')" }
        $pr = @($e.PlannedReviews | Where-Object { $_ })
        if ($pr.Count -gt 0) { Add "  - в плане повторения: $($pr -join ' · ')" }
      }
      if ($e.Summary) { Add "  - итог: $($e.Summary)" }
    }
    if ($mi -ge 1) {
      $name = ('{0:D4}-{1:D2} {2}.md' -f $y, $mo, $monthNames[$mo])
      [void](New-Item -ItemType Directory -Force $archiveDir)
      [IO.File]::WriteAllText((Join-Path $archiveDir $name), $sb.ToString().TrimEnd() + "`n", $enc)
      $archiveLinks += "- [$($monthNames[$mo]) $y](<$(Rel-Path (Join-Path $archiveDir $name) (Split-Path $outFile -Parent))>) · занятий: $($mDone.Count) · новых тем: $mNew · повторений: $mRev"
    }
  }
  $sb = $mainSb
  if ($archiveLinks.Count -gt 0) {
    Add ''
    Add '---'
    Add ''
    Add '## 🗄️ Архив'
    Add ''
    foreach ($l in $archiveLinks) { Add $l }
  }
  [IO.File]::WriteAllText($outFile, $sb.ToString().TrimEnd() + "`n", $enc)
  Write-Output "Календарь обновлён: $outFile (записей журнала: $($entries.Count))"
}

# --- !Главная.md: прогресс между строками «<!-- >>> ПРОГРЕСС» и «<!-- <<< ПРОГРЕСС», остальной текст не трогается ---
$homeJs = Join-Path $CourseDir '!Главная.md'
if (Test-Path $homeJs) {
  function Short-Date([string]$s) {
    try { return ([datetime]::ParseExact($s.Trim(), 'yyyy-MM-dd', $null)).ToString('dd.MM') } catch { return $s }
  }
  function Fm-Val($fm, [string]$k) { return [string](@(To-List $fm[$k]) -join ', ') }
  function Num-Key([string]$n) { try { return [version]$n } catch { return [version]'999.0' } }
  function Grade-Mark([string]$g) { if ($grades[$g]) { return "$($grades[$g]) $g" }; return $g }

  # ближайшее занятие в плане: для новой темы и для рассказа
  $plannedNew = @{}
  $plannedTell = @{}
  foreach ($e in ($entries.Values | Where-Object { (Get-Kind $_) -eq 'plan' } | Sort-Object Date)) {
    foreach ($n in $e.PlannedNew) { if ($n -and -not $plannedNew.ContainsKey($n)) { $plannedNew[$n] = $e.Date } }
    foreach ($t in $e.PlannedTell) {
      $n = ($t.Trim() -split '\s+', 2)[0]
      if ($n -and -not $plannedTell.ContainsKey($n)) { $plannedTell[$n] = $e.Date }
    }
  }

  $js = New-Object System.Collections.Generic.List[string]
  $js.Add('<!-- >>> ПРОГРЕСС: собирается скриптом после каждого занятия, правки вручную перезапишутся -->')
  $js.Add('')
  $js.Add('| Изучено тем | На повторении | В рассказе | Освоено |')
  $js.Add('| :---------: | :-----------: | :--------: | :-----: |')
  $js.Add("| **$learnedTotal / $($lessons.Count)** | $($statusCount['на повторении']) | $($statusCount['рассказ']) | $($statusCount['освоена']) |")
  $js.Add('')

  # Тема в рассказе и очередь рассказов
  $telling = @(); $queueP = @()
  foreach ($num in ($lessons.Keys | Sort-Object { Num-Key $_ })) {
    $fm = $lessonFm[$lessons[$num]]
    $st = Fm-Val $fm 'статус'; $tn = Fm-Val $fm 'рассказ'
    if ($st -eq 'рассказ') {
      $t = "$num $(Lesson-Title $num)"
      if ($tn) { $t += " — рассказ $tn/3" }
      if ($plannedTell.ContainsKey($num)) { $t += " в плане на $(Short-Date $plannedTell[$num])" }
      $telling += $t
    } elseif ($st -eq 'на повторении' -and $tn) { $queueP += "$num (рассказ $tn)" }
  }
  $nextNewP = @($lessons.Keys | Where-Object { (Fm-Val $lessonFm[$lessons[$_]] 'статус') -eq 'новая' } | Sort-Object { Num-Key $_ } | Select-Object -First 1)
  $tellText = '—'; if ($telling) { $tellText = $telling -join '; ' }
  $queueText = @($queueP)
  if ($nextNewP) { $queueText += "потом $($nextNewP[0]) $(Lesson-Title $nextNewP[0])" }
  $js.Add("**Сейчас в рассказе:** $tellText  ")
  $js.Add("**Очередь:** $(if ($queueText) { $queueText -join ' → ' } else { '—' })")
  $js.Add('')

  # Ближайшие повторения — таблица
  $due = @()
  foreach ($num in $lessons.Keys) {
    $fm = $lessonFm[$lessons[$num]]
    if ((Fm-Val $fm 'статус') -eq 'на повторении' -and (Fm-Val $fm 'следующее_повторение')) {
      $due += [pscustomobject]@{ Num = $num; Next = (Fm-Val $fm 'следующее_повторение'); Fm = $fm }
    }
  }
  $js.Add('### 🔁 Ближайшие повторения'); $js.Add(''); $js.Add('⏰ — срок наступил'); $js.Add('')
  $js.Add('| Срок | Тема | Интервал | Оценка |')
  $js.Add('| ---- | ---- | -------: | ------ |')
  foreach ($d in @($due | Sort-Object Next, @{ Expression = { Num-Key $_.Num } })) {
    $sd = Short-Date $d.Next
    if ($d.Next -le $Today) { $sd = "⏰ $sd" }
    $iv = Fm-Val $d.Fm 'интервал'; if ($iv -match '^\d+$') { $iv = "$iv дн." }
    $js.Add("| $sd | $($lessons[$d.Num]) | $iv | $(Grade-Mark (Fm-Val $d.Fm 'последняя_оценка')) |")
  }
  $js.Add('')

  # Все темы по блокам — списки со ссылками на уроки
  $js.Add('### 🗺 Все темы'); $js.Add(''); $js.Add('✅ освоена · 🔁 на повторении · 🗣️ рассказ N/3 · 📌 в плане · ⬜ ещё не изучалась')
  $curBlock = $null
  foreach ($num in ($lessons.Keys | Sort-Object { Num-Key $_ })) {
    $file = $lessons[$num]
    $fm = $lessonFm[$file]
    $block = Fm-Val $fm 'блок'
    if ($block -ne $curBlock) {
      $js.Add(''); $js.Add("**Блок $($block -replace '\s*—\s*', ' · ')**")
      $curBlock = $block
    }
    $st = Fm-Val $fm 'статус'
    $tn = Fm-Val $fm 'рассказ'
    $mark = '⬜'; $info = @()
    switch ($st) {
      'освоена' { $mark = '✅' }
      'рассказ' {
        $mark = '🗣️'
        if ($tn) { $info += "рассказ $tn/3" }
        if ($plannedTell.ContainsKey($num)) { $info += "📌 $(Short-Date $plannedTell[$num])" }
      }
      'на повторении' {
        $mark = '🔁'
        if ($tn) { $info += "рассказ $tn/3 в очереди" }
      }
      default {
        if ($plannedNew.ContainsKey($num)) { $mark = '📌'; $info += "в плане $(Short-Date $plannedNew[$num])" }
      }
    }
    if ($st -eq 'новая' -or -not $st) { $line = "- $mark $file" } else { $line = "- $mark [$file](<Уроки/$file.md>)" }
    if ($info.Count -gt 0) { $line += ' — ' + ($info -join ' · ') }
    $js.Add($line)
  }
  $js.Add('')
  $js.Add('<!-- <<< ПРОГРЕСС -->')

  $lines = [IO.File]::ReadAllText($homeJs, $enc) -split '\r?\n'
  $out = New-Object System.Collections.Generic.List[string]
  $skip = $false; $found = $false
  foreach ($line in $lines) {
    if ($line -match '^<!-- >>> ПРОГРЕСС') { $skip = $true; $found = $true; foreach ($p in $js) { $out.Add($p) }; continue }
    if ($skip) { if ($line -match '^<!-- <<< ПРОГРЕСС') { $skip = $false }; continue }
    $out.Add($line)
  }
  if (-not $found) { Write-Output '⚠️ В !Главная.md нет строки «<!-- >>> ПРОГРЕСС» — прогресс не записан.' }
  else {
    [IO.File]::WriteAllText($homeJs, (($out -join "`n").TrimEnd() + "`n"), $enc)
    Write-Output "Главная обновлена: $homeJs"
  }
} else {
  Write-Output '⚠️ Нет файла !Главная.md — прогресс не записан.'
}

# Ссылки: [[…]] → обычные Markdown-ссылки, битые пути — по имени файла (после сборки календаря и главной)
& node (Join-Path $PSScriptRoot 'fix-links.js') $CourseDir
if ($LASTEXITCODE -ne 0) { Write-Output '⚠️ fix-links.js завершился с ошибкой — ссылки не проверены.' }

# Проверка: пустые заметки (0 байт) — признак сбоя записи, их надо восстановить.
$empty = @(@(Get-ChildItem (Join-Path $CourseDir 'Уроки') -Filter *.md) + $journalFiles | Where-Object { $_.Length -eq 0 })
foreach ($f in $empty) { Write-Output ("⚠️ ПУСТОЙ ФАЙЛ: {0}" -f $f.FullName.Substring($CourseDir.Length + 1)) }
if ($empty.Count -eq 0) { Write-Output 'Пустых заметок нет.' }

# --- Сводка для агента: всё, что нужно для открытия занятия и плана, без чтения уроков ---
if (-not $PlanFor) { $PlanFor = ([datetime]::ParseExact($Today, 'yyyy-MM-dd', $null)).AddDays(1).ToString('yyyy-MM-dd') }
function S-Val($fm, [string]$k) { return [string](@(To-List $fm[$k]) -join ', ') }
function S-Key([string]$n) { try { return [version]$n } catch { return [version]'999.0' } }
$rows = foreach ($num in $lessons.Keys) {
  $fm = $lessonFm[$lessons[$num]]
  [pscustomobject]@{
    Num = $num; File = $lessons[$num]; St = (S-Val $fm 'статус'); Iv = (S-Val $fm 'интервал')
    Next = (S-Val $fm 'следующее_повторение'); Grade = (S-Val $fm 'последняя_оценка')
    Tell = (S-Val $fm 'рассказ'); Miss = (S-Val $fm 'промах')
  }
}
function S-Line($r) {
  $s = "  $($r.Num) $(Lesson-Title $r.Num)"
  if ($r.Next) { $s += " · срок $($r.Next)" }
  if ($r.Iv) { $s += " · инт $($r.Iv)" }
  if ($r.Grade) { $s += " · $($r.Grade)" }
  if ($r.Miss) { $s += " · промах: $($r.Miss)" }
  return $s
}
Write-Output ''
Write-Output "=== Сводка · сегодня $Today · план на $PlanFor ==="
$todayNote = $entries[$Today]
if ($todayNote) { Write-Output "Журнал на сегодня: JS $Today — статус «$($todayNote.Status)»" } else { Write-Output "Журнал на сегодня: заметки JS $Today нет" }
$lastPlan = @($entries.Values | Where-Object { $_.Status -eq 'план' } | Sort-Object Date | Select-Object -Last 1)
if ($lastPlan) { Write-Output "Последний план: JS $($lastPlan[0].Date)" }
Write-Output "Повторения к $PlanFor (просроченные первыми, при равенстве — меньший интервал):"
$dueRows = @($rows | Where-Object { $_.St -eq 'на повторении' -and $_.Next -and $_.Next -le $PlanFor } |
  Sort-Object Next, @{ Expression = { [int]("0$($_.Iv)") } }, @{ Expression = { S-Key $_.Num } })
if ($dueRows.Count -eq 0) { Write-Output '  (нет)' } else { foreach ($r in $dueRows) { Write-Output (S-Line $r) } }
$telling = @($rows | Where-Object { $_.St -eq 'рассказ' })
if ($telling) { foreach ($r in $telling) { Write-Output "В рассказе: $($r.Num) $(Lesson-Title $r.Num) → следующий рассказ $($r.Tell)$(if ($r.Miss) { " · промах: $($r.Miss)" })" } } else { Write-Output 'В рассказе: (нет)' }
$queue = @($rows | Where-Object { $_.St -eq 'на повторении' -and $_.Tell } | Sort-Object { S-Key $_.Num })
Write-Output ("Очередь рассказов: " + $(if ($queue) { ($queue | ForEach-Object { "$($_.Num) (рассказ $($_.Tell))" }) -join ', ' } else { '(пусто)' }))
$nextNew = @($rows | Where-Object { $_.St -eq 'новая' } | Sort-Object { S-Key $_.Num } | Select-Object -First 1)
Write-Output ("Следующая новая тема: " + $(if ($nextNew) { "$($nextNew[0].Num) $(Lesson-Title $nextNew[0].Num)" } else { '(все изучены)' }))
$later = @($rows | Where-Object { $_.St -eq 'на повторении' -and $_.Next -and $_.Next -gt $PlanFor } | Sort-Object Next | Select-Object -First 4)
if ($later) { Write-Output ("Дальше по срокам: " + (($later | ForEach-Object { "$($_.Num) $($_.Next)" }) -join ', ')) }

# Rough speech-to-text with the Windows built-in recogniser (System.Speech, en-US), used only to catch garbled,
# repeated or missing words in TTS takes. No install needed. Input: a text file listing 16 kHz mono PCM WAVs.
# Output: one "path<TAB>transcript<TAB>mean confidence" line per file.
param([Parameter(Mandatory = $true)][string]$List)
Add-Type -AssemblyName System.Speech
$culture = New-Object System.Globalization.CultureInfo 'en-US'
foreach ($f in Get-Content $List) {
    if (-not $f) { continue }
    $e = New-Object System.Speech.Recognition.SpeechRecognitionEngine $culture
    $e.LoadGrammar((New-Object System.Speech.Recognition.DictationGrammar))
    $e.InitialSilenceTimeout = [TimeSpan]::FromSeconds(3)
    $e.EndSilenceTimeout = [TimeSpan]::FromSeconds(0.6)
    $e.SetInputToWaveFile($f)
    $words = @(); $conf = @()
    try {
        while ($true) {
            $r = $e.Recognize()
            if ($null -eq $r) { break }
            $words += $r.Text; $conf += $r.Confidence
        }
    } catch { }
    $e.Dispose()
    $c = if ($conf.Count) { ($conf | Measure-Object -Average).Average } else { 0 }
    "{0}`t{1}`t{2:N3}" -f $f, ($words -join ' '), $c
}

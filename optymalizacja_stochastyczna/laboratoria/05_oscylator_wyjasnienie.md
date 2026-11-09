# Oscylator harmoniczny: LMS vs RLS (wyjaśnienie zad. 1–5)

Model: $x_{k+1} = a_1 x_k + a_2 x_{k-1} + w_k$, gdzie $w_k \sim \mathcal{N}(0, \sigma^2)$ i $\sigma = 0.05$.

Dla $\omega_0 = 0.2\pi$, $\zeta = 0.05$ i $\Delta t = 1$ prawdziwe wartości to $a_1 \approx 1.569$ oraz $a_2 \approx -0.939$.

**Generowanie danych.** Startujemy z wychylenia $x_0 = x_1 = 1$. Bez szumu drgania by wygasły, a szum $w_k$ cały czas je podtrzymuje. Dlatego sygnał wygląda jak „zaszumiona sinusoida” o okresie ok. 10 próbek, bo $2\pi/\omega_0 = 10$.

## Zapis jako regresja liniowa

Wprowadzamy wektor regresora i wektor parametrów:

$$\varphi_k = \begin{bmatrix} x_k \\ x_{k-1} \end{bmatrix}, \qquad
\theta = \begin{bmatrix} a_1 \\ a_2 \end{bmatrix}, \qquad
\hat x_{k+1} = \theta^T \varphi_k .$$

Błąd predykcji to $e_k = x_{k+1} - \theta_k^T \varphi_k$. To to samo co w AR(1), tylko parametr jest teraz wektorem, a nie liczbą.

## Zadanie 1: LMS

Tak jak przy AR(1), robimy spadek gradientu po $\tfrac12 e_k^2$:

$$\theta_{k+1} = \theta_k + \mu\, e_k\, \varphi_k .$$

**Wynik dla μ = 0.01: LMS praktycznie nie zbiega.** Po 1000 krokach $a_1 \approx 0.29$, a powinno być $1.57$. To nie jest błąd w kodzie. Szybkość zbieżności LMS zależy od wartości własnych macierzy korelacji

$$R = \mathbb{E}[\varphi_k \varphi_k^T] .$$

- Sygnał ma małą energię: $\mathbb{E}[x^2] \approx 0.05$, bo $\sigma$ jest małe.
- $x_k$ i $x_{k-1}$ są silnie skorelowane, więc macierz $R$ jest źle uwarunkowana. Jej wartości własne to $\lambda_{min} \approx 0.009$ i $\lambda_{max} \approx 0.09$.
- Najwolniejszy kierunek zbiega ze stałą czasową $\tau \approx 1/(\mu\lambda_{min}) \approx 10\,000$ kroków, czyli o wiele więcej niż $N = 1000$.

## Zadanie 2: RLS z zapominaniem λ

RLS w każdym kroku dokładnie minimalizuje ważoną sumę błędów

$$\sum_{i \le k} \lambda^{k-i} e_i^2 .$$

Stare próbki mają wagę $\lambda^{k-i}$, więc są stopniowo „zapominane”. Rekurencyjnie wygląda to tak:

$$K_k = \frac{P_k \varphi_k}{\lambda + \varphi_k^T P_k \varphi_k}, \qquad
\theta_{k+1} = \theta_k + K_k e_k, \qquad
P_{k+1} = \frac{P_k - K_k \varphi_k^T P_k}{\lambda} .$$

$P_k$ to (przeskalowana) odwrotność macierzy korelacji danych. Inicjalizujemy ją jako $P_0 = \delta I$ z dużym $\delta$, co oznacza „nic nie wiemy o parametrach”.

Kluczowa różnica względem LMS: RLS mnoży gradient przez $P \approx R^{-1}$. To wyrównuje szybkość zbieżności we wszystkich kierunkach, więc złe uwarunkowanie i mała energia sygnału nie mają znaczenia. Dlatego RLS zbiega w kilka–kilkanaście kroków, a LMS przy tym samym sygnale „stoi w miejscu”.

## Zadanie 3: wykres zbieżności

Na jednym wykresie są $a_1(k)$ i $a_2(k)$ z obu metod:

- **RLS** prawie natychmiast dochodzi do prawdziwych wartości i dalej lekko oscyluje wokół nich. To szum, bo przy $\lambda = 0.98$ pamięta tylko ok. $1/(1-\lambda) = 50$ ostatnich próbek.
- **LMS (μ = 0.01)** powoli pełznie od zera i do końca nie dochodzi.

## Zadanie 4: średni błąd predykcji

Liczymy $E = \frac{1}{N}\sum_k e_k^2$, gdzie $e_k$ to błąd *przed* aktualizacją parametrów, czyli prawdziwa predykcja „w przód”.

| metoda | E |
|---|---|
| LMS (μ = 0.01) | ≈ 0.036 |
| RLS (λ = 0.98) | ≈ 0.0031 |
| dolna granica $\sigma^2$ | 0.0025 |

Dolna granica wynosi $\sigma^2$, bo nawet znając dokładnie $a_1, a_2$, nie przewidzimy szumu $w_k$. RLS jest bardzo blisko tej granicy. LMS ma błąd ponad 10 razy większy, bo przez większość czasu używa złych parametrów.

## Zadanie 5: wpływ μ i λ

**LMS: μ.** Większe μ daje szybszą zbieżność, ale większy szum estymaty, a za duże μ prowadzi do niestabilności. Warunek stabilności to $\mu < 2/\lambda_{max}$. Tutaj w praktyce μ musi być mniejsze, bo na starcie $x_0 = 1$ daje dużo większą energię niż w stanie ustalonym.

| μ | E | komentarz |
|---|---|---|
| 0.01 | 0.036 | za wolno, nie zbiega |
| 0.1 | 0.016 | nadal za wolno |
| 0.5 | 0.0063 | zbiega w ok. 600 kroków |
| 1.0 | 0.0057 | najlepszy kompromis |
| 2.0 | 0.019 | duże oscylacje na starcie i szum |
| ≥ 5 | — | rozbiega się |

Sensowne μ zależy od skali sygnału. Wartość 0.01 z treści jest za mała dla $\sigma = 0.05$. Problem rozwiązuje znormalizowany LMS (NLMS), czyli krok $\mu / \|\varphi_k\|^2$.

**RLS: λ.** Pamięć efektywna to ok. $1/(1-\lambda)$ próbek.

- Mniejsze λ (np. 0.9, pamięć ok. 10 próbek): estymata szybko reaguje, ale mocno szumi, więc E jest nieco większe.
- λ bliskie 1 (pamięć długa, λ = 1 to zwykłe OLS liczone rekurencyjnie): estymata jest gładka i E najmniejsze, ale wolno reaguje na zmiany parametrów.

Przy stałych parametrach najlepsze jest λ → 1. Mniejsze λ opłaca się dopiero, gdy parametry zmieniają się w czasie, jak w zadaniu z gwiazdką.

**Podsumowanie:** RLS zbiega dużo szybciej i daje mniejszy błąd, bo uwzględnia korelację danych przez macierz $P$. Kosztuje za to $O(n^2)$ na krok wobec $O(n)$ dla LMS (tu $n = 2$, więc bez znaczenia). LMS jest prostszy, ale bardzo wrażliwy na dobór μ i na skalę sygnału.

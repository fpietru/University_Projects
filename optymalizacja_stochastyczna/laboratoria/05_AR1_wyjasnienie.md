# AR(1) i LMS: wyjaśnienie rozwiązań (zad. 1–3)

Model: $x_{k+1} = \beta x_k + w_k$, gdzie $w_k \sim \mathcal{N}(0,1)$ i $\beta = -0.99$.

## Zadanie 1: estymator LMS

**Skąd się bierze wzór.** Znając $\beta_k$, przewidujemy następną próbkę jako $\hat x_{k+1} = \beta_k x_k$. Błąd tej predykcji wynosi

$$e_k = x_{k+1} - \beta_k x_k .$$

Chcemy, żeby $e_k^2$ było małe. Gradient $\tfrac12 e_k^2$ po $\beta$ to $-e_k x_k$. Robimy więc mały krok w przeciwną stronę:

$$\beta_{k+1} = \beta_k + \mu\, e_k\, x_k .$$

Tak działa LMS: spadek gradientu, w którym w każdym kroku patrzymy tylko na jedną próbkę. Estymatą jest ostatnia wartość, $\hat\beta = \beta_N$.

**Przedział ufności.** $\hat\beta$ zależy od wylosowanego szumu, więc jest zmienną losową. Najprościej zbadać jej rozkład empirycznie:

1. generujemy $M = 1000$ niezależnych realizacji procesu,
2. dla każdej liczymy $\hat\beta$ metodą LMS,
3. bierzemy kwantyle 2.5% i 97.5% otrzymanych wartości.

Ten przedział zawiera 95% estymat (to tzw. przedział percentylowy). W treści zadania „poziom istotności 0.95” oznacza w praktyce poziom ufności 0.95, czyli $\alpha = 0.05$.

**Czego się spodziewać.** Średnia z estymat wychodzi ok. $-0.965$, a nie $-0.99$, więc LMS ze stałym krokiem jest lekko **obciążony** w stronę zera. Przy $\beta$ bliskim $-1$ kolejne próbki są silnie skorelowane, a LMS nigdy nie przestaje się „ruszać”, bo każdy nowy szum przesuwa estymatę. Prawdziwe $\beta$ i tak mieści się w przedziale.

## Zadanie 2: wpływ kroku μ

Podstawiamy model do wzoru LMS. Dla błędu $\tilde\beta_k = \beta_k - \beta$ dostajemy

$$\tilde\beta_{k+1} = (1 - \mu x_k^2)\,\tilde\beta_k + \mu x_k w_k .$$

Błąd maleje, gdy średnio $|1 - \mu x_k^2| < 1$, czyli

$$0 < \mu < \frac{2}{\mathbb{E}[x^2]}, \qquad \mathbb{E}[x^2] = \frac{1}{1-\beta^2} \approx 50 \;\Rightarrow\; \mu_{max} \approx 0.04 .$$

Szybkość zbieżności zależy od czynnika $(1-\mu\,\mathbb{E}[x^2])$. Im większe μ, tym szybciej błąd maleje.

**Wnioski z wykresu i tabeli:**

- **μ = 0.0005**: najwolniejsza zbieżność (ok. 150–200 kroków), ale najmniejszy rozrzut estymaty.
- **μ = 0.001**: szybsza zbieżność, nadal mały rozrzut. Rozsądny wybór.
- **μ = 0.005**: zbiega w kilkadziesiąt kroków, ale estymata mocno szumi (std ok. 3 razy większe).
- **μ = 0.01**: zbiega bardzo szybko, ale przy dużych $|x_k|$ krok „przestrzeliwuje”. Na wykresie widać chwilowe wybuchy, a ok. 6% realizacji się rozbiega. Jesteśmy blisko granicy stabilności. Granica praktyczna jest niższa niż $2/\mathbb{E}[x^2]$, bo pojedyncze $x_k^2$ bywają dużo większe od średniej.
- **μ = 0.05 > μ_max**: algorytm jest niestabilny i większość realizacji się rozbiega.

Ogólnie: większe μ daje szybszą zbieżność, ale większy szum i ryzyko niestabilności. Mniejsze μ daje dokładniejszy, ale wolniejszy estymator.

## Zadanie 3: LMS a OLS

OLS minimalizuje sumę $\sum_k (x_{k+1} - \beta x_k)^2$ od razu na całych danych. Przyrównujemy pochodną do zera i dostajemy

$$\hat\beta_{OLS} = \frac{\sum_k x_k x_{k+1}}{\sum_k x_k^2}.$$

**Wyniki (te same 1000 realizacji):**

| | średnia | std |
|---|---|---|
| LMS (μ = 0.001) | ≈ −0.965 | ≈ 0.025 |
| OLS | ≈ −0.986 | ≈ 0.008 |

**Wnioski:**

- OLS jest dokładniejszy: ma ok. 3 razy mniejszy rozrzut i prawie nie ma obciążenia. Wykorzystuje wszystkie $N$ próbek z jednakową wagą, więc jego wariancja maleje jak $1/N$.
- Wariancja LMS ze stałym krokiem nie maleje z $N$, tylko zależy od μ. Algorytm „pamięta” efektywnie tylko ostatnie ok. $1/(\mu\,\mathbb{E}[x^2])$ próbek.
- Zaleta LMS: działa online, kosztuje $O(1)$ na próbkę i potrafi **śledzić** parametr, który zmienia się w czasie. OLS uśrednia wszystko i tego nie potrafi. Ma to znaczenie w zadaniu z oscylatorem o zmiennym $\omega_0$.

# autoThresholdR 🎯

🇪🇸 **[Versión en Español abajo]**

---

## 🇬🇧 English

`autoThresholdR` is an R package designed to **find the optimal decision threshold** in binary classification problems (yes/no) when your model outputs **probabilities**. 
Instead of defaulting to an arbitrary `0.5` threshold, this package helps you choose a **justified** threshold based on:
* **Business value** (real-world costs and benefits).
* **Classic ML metrics** (F1-score, F-beta, or maximum recall at a minimum precision).

Additionally, it includes a **profit vs. threshold curve** and a mini **calibration report**.

### 1) What is this package for?
When you train a classification model (fraud detection, default risk, churn, disease diagnosis...), the output is usually a probability:
* `p_hat = 0.83` → "83% probability of being positive"
* `p_hat = 0.12` → "12% probability of being positive"

But in the real world, you must make a hard decision:
* Do I act? (yes/no)
* Do I call the customer? (yes/no)
* Do I block the transaction? (yes/no)

To convert probabilities into actionable decisions, you need a **threshold**:
* If `p_hat >= threshold` → predict "positive"
* If `p_hat < threshold` → predict "negative"

#### The Problem
Using `0.5` as the default threshold is usually a bad idea because:
1. Classes might be heavily imbalanced (very few positives).
2. Errors do not carry the same cost:
   * A **False Negative** (failing to detect fraud) can be extremely expensive.
   * A **False Positive** (blocking a healthy customer) also has a business cost.
3. In business contexts, the correct approach is to optimize the decision using an economic criterion.

#### The Solution
`autoThresholdR` iterates over a grid of possible thresholds (0.01 to 0.99), evaluates the confusion matrix (TP/FP/FN/TN) for each, and selects the optimal threshold based on the criterion you define.

### 2) Why is it useful? (Value Proposition)

**For Business / Clients:**
* Chooses the threshold that **maximizes expected profit** based on real costs/benefits.
* Provides a clear explanation: *"We use this threshold because it saves the most money / generates the highest profit."*
* Generates an easy-to-understand chart for stakeholders: **Profit vs. Threshold**.

**For Data Science / ML:**
* Avoids arbitrary decisions (like 0.5).
* Allows threshold optimization by:
  * **F1-score** (balancing precision and recall).
  * **F-beta** (prioritizing recall or precision).
  * **Max recall** while meeting a strict **minimum precision** constraint.

### 3) Basic Concepts
In binary classification:

* **TP** (True Positive): Predicted positive, and it was positive (Hit).
* **FP** (False Positive): Predicted positive, but it was negative (False alarm).
* **FN** (False Negative): Predicted negative, but it was positive (Missed detection).
* **TN** (True Negative): Predicted negative, and it was negative (Hit).

*Rule of thumb:*
* If the cost of an **FN** is high, you need a **lower threshold** (detect more positives, even if FP increases).
* If the cost of an **FP** is high, you need a **higher threshold** (fewer false alarms, even if you miss some positives).

### 4) Installation

**Option A: Install from GitHub**
```r
install.packages("remotes")
remotes::install_github("YOURUSERNAME/autoThresholdR")
library(autoThresholdR)
```

**Option B: Install locally (from source)**
Inside the RStudio project:
```r
install.packages(c("devtools", "roxygen2", "testthat", "ggplot2"))
devtools::document()
devtools::install()
library(autoThresholdR)
```

### 5) Usage Example
This example creates simulated data (so anyone can run it) and calculates the optimal threshold for a business scenario:

```r
set.seed(1)
y <- rbinom(200, 1, 0.35)
p <- pmin(pmax(y + rnorm(200, 0, 0.9), 0), 1)

res <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 100,     # Benefit for correctly predicting a positive
  cost_fp = 20,      # Cost of a false alarm
  cost_fn = 120,     # Cost of a missed positive
  cost_tn = 0,
  method = "maximize_profit",
  lang = "en"
)

res$threshold_opt
res$expected_profit
res$confusion
res$metrics_at_opt
res$explanation
```

#### How to interpret the result?
* `threshold_opt`: The recommended threshold. If it's low (e.g., 0.04), it means false negatives are very expensive, so the model must be "aggressive" in detecting positives.
* `expected_profit`: The expected profit using this threshold based on your inputs.
* `confusion`: Shows TP/FP/FN/TN for that specific threshold.
* `metrics_at_opt`: Shows Precision, Recall, and F1 at that threshold.

### 6) Profit Curve (For decision making and presentations)
The curve shows how expected profit changes as you vary the decision threshold.


```r
plot_profit_curve(res$curve, lang = "en")
```
* **X-axis:** Threshold
* **Y-axis:** Expected Profit
* The peak of the curve corresponds to the optimal threshold.

### 7) Other Optimization Methods (Metrics)

**A) Maximize F1**
```r
res_f1 <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "maximize_f1",
  lang = "en"
)
```
*F1 is the harmonic mean of Precision and Recall.*

**B) Maximize F-beta (beta > 1 prioritizes recall)**
```r
res_f2 <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "maximize_fbeta",
  beta = 2,
  lang = "en"
)
```
* *β = 1* → F1 (balance)
* *β > 1* → Prioritizes RECALL
* *β < 1* → Prioritizes PRECISION

**C) Maximum Recall at Minimum Precision**
Example: *"I want to detect as many positives as possible, but precision cannot drop below 90%."*
```r
res_rp <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "max_recall_at_precision",
  min_precision = 0.90,
  lang = "en"
)
```

**Methods Summary**
| Method | When to use it |
|---|---|
| `maximize_profit` | When you know real-world business costs. |
| `maximize_f1` | When costs are unknown and you want balanced metrics. |
| `maximize_fbeta` | When you explicitly prefer recall or precision. |
| `max_recall_at_precision` | When there are regulatory or strict commercial constraints. |

### 8) Calibration Report (Quick Check)
If a model is well-calibrated, the average predicted probability should match the actual event frequency.


```r
cal <- calibration_report(y, p, bins = 10, lang = "en")
cal$message
cal$bins
plot_calibration(cal, lang = "en")
```

### 9) Recommended Workflow in a Real Project
1. Train any model that outputs probabilities (`p_hat`).
2. Use a **Validation set** (not the train set) to search for the threshold.
3. Define real business costs/benefits with stakeholders.
4. Calculate `opt_threshold()` and document the chosen threshold.
5. Apply that exact threshold to the **Test set** and in Production.

---

## 🇪🇸 Español

`autoThresholdR` es un paquete en R para **elegir el umbral de decisión óptimo** en problemas de clasificación binaria (sí/no) cuando tu modelo devuelve **probabilidades**.  
En vez de usar el típico umbral `0.5` "porque sí", este paquete te ayuda a elegir un umbral **justificado**:
* Por **valor de negocio** (costes/beneficios reales).
* Por métricas clásicas (F1 / F-beta / recall con precisión mínima).

Además, incluye una **curva de ganancia vs. umbral** y un mini **informe de calibración**.

### 1) ¿Para qué sirve este paquete?
Cuando entrenas un modelo de clasificación (fraude, impago, churn, enfermedad…), lo habitual es obtener una probabilidad:
* `p_hat = 0.83` → "83% de probabilidad de positivo"
* `p_hat = 0.12` → "12% de probabilidad de positivo"

Pero en la vida real hay que tomar una decisión de negocio:
* ¿Actúo? (sí/no)
* ¿Llamo al cliente? (sí/no)
* ¿Bloqueo la operación? (sí/no)

Para convertir probabilidades en decisiones (sí/no) necesitas un **umbral**:
* si `p_hat >= umbral` → predigo "positivo"
* si `p_hat < umbral` → predigo "negativo"

#### El Problema
Usar `0.5` como umbral por defecto suele ser mala idea, porque:
1. Las clases pueden estar muy desbalanceadas (pocos positivos).
2. Los errores no cuestan lo mismo:
   * Un **falso negativo** (no detectar fraude) puede costar mucho dinero.
   * Un **falso positivo** (bloquear a un cliente sano) también tiene coste y fricción.
3. En negocio, lo correcto es optimizar la decisión con un criterio económico.

#### La Solución
`autoThresholdR` prueba un grid de umbrales (0.01…0.99), calcula qué pasa con cada uno (TP/FP/FN/TN) y elige automáticamente el umbral óptimo según el criterio que definas.

### 2) ¿Qué valor aporta? (Por qué es útil)

**Para negocio / cliente:**
* Permite elegir el umbral que **maximiza la ganancia esperada** según costes y beneficios reales.
* Da una explicación clara: *"usamos este umbral porque es el que más dinero ahorra / más beneficio genera"*.
* Genera una gráfica fácil de presentar a directivos: **ganancia vs. umbral**.

**Para Data Science / ML:**
* Evita tomar decisiones arbitrarias (0.5).
* Permite optimizar el umbral por:
  * **F1** (equilibrio precision/recall).
  * **F-beta** (priorizar recall o precision).
  * **Máximo recall** cumpliendo una **precisión mínima**.

### 3) Conceptos básicos
En clasificación binaria:
* **TP** (True Positive): Predigo positivo y era positivo (acierto).
* **FP** (False Positive): Predigo positivo pero era negativo (falsa alarma).
* **FN** (False Negative): Predigo negativo pero era positivo (se me escapa un positivo).
* **TN** (True Negative): Predigo negativo y era negativo (acierto).

*Regla general:*
* Si el coste de **FN** es alto, conviene un umbral más bajo (detectas más positivos, aunque suban los FP).
* Si el coste de **FP** es alto, conviene un umbral más alto (menos falsas alarmas, aunque se te escapen positivos).

### 4) Instalación

**Opción A: Instalar desde GitHub**
```r
install.packages("remotes")
remotes::install_github("TUUSUARIO/autoThresholdR")
library(autoThresholdR)
```

**Opción B: Instalar en local (desde el código fuente)**
Dentro del proyecto del paquete en RStudio:
```r
install.packages(c("devtools","roxygen2","testthat","ggplot2"))
devtools::document()
devtools::install()
library(autoThresholdR)
```

### 5) Ejemplo de uso
Este ejemplo crea datos simulados (para que cualquiera pueda ejecutarlo) y calcula el umbral óptimo orientado a negocio:

```r
set.seed(1)
y <- rbinom(200, 1, 0.35)
p <- pmin(pmax(y + rnorm(200, 0, 0.9), 0), 1)

res <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 100,     # beneficio por acertar un positivo
  cost_fp = 20,      # coste por falsa alarma
  cost_fn = 120,     # coste por positivo no detectado
  cost_tn = 0,
  method = "maximize_profit",
  lang = "es"
)

res$threshold_opt
res$expected_profit
res$confusion
res$metrics_at_opt
res$explanation
```

#### ¿Cómo interpretar el resultado?
* `threshold_opt`: Es el umbral recomendado. Si sale muy bajo (ej: 0.04), suele ser porque los falsos negativos son muy caros y conviene "ser agresivo" detectando positivos.
* `expected_profit`: Es la ganancia esperada con ese umbral según tus métricas.
* `confusion`: Muestra los TP/FP/FN/TN obtenidos para ese umbral exacto.
* `metrics_at_opt`: Muestra la Precisión, Recall y F1 en ese umbral.

### 6) Curva de ganancia (Para decidir y presentar)
La curva muestra visualmente cómo cambia la ganancia de negocio al variar el umbral:

```r
plot_profit_curve(res$curve, lang = "es")
```
* **Eje X:** Umbral
* **Eje Y:** Ganancia
* El máximo (pico) de la curva corresponde al umbral óptimo de la función.

### 7) Otros modos de optimización (Métricas)

**A) Maximizar F1**
```r
res_f1 <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "maximize_f1",
  lang = "es"
)
```
*F1 es la media armónica que busca el equilibrio perfecto entre Precision y Recall.*

**B) Maximizar F-beta (beta > 1 prioriza recall)**
```r
res_f2 <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "maximize_fbeta",
  beta = 2,
  lang = "es"
)
```
* *β = 1* → F1 (equilibrio)
* *β > 1* → Prioriza RECALL
* *β < 1* → Prioriza PRECISION

**C) Máximo recall con precisión mínima**
Ejemplo: *"Quiero detectar el máximo número de positivos posibles, pero no quiero que mi precisión caiga por debajo del 90%".*
```r
res_rp <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "max_recall_at_precision",
  min_precision = 0.90,
  lang = "es"
)
```

**Resumen de métodos**
| Método | Cuándo usarlo |
|---|---|
| `maximize_profit` | Cuando conocemos los costes/beneficios reales de negocio. |
| `maximize_f1` | Cuando no conocemos costes y queremos un equilibrio técnico. |
| `maximize_fbeta` | Cuando preferimos orientar el modelo a recall o a precision explícitamente. |
| `max_recall_at_precision` | Cuando hay restricciones normativas, regulatorias o comerciales estrictas. |

### 8) Informe de calibración (Comprobación rápida)
Si el modelo está bien calibrado, la probabilidad media predicha debería parecerse mucho a la frecuencia real del evento.

```r
cal <- calibration_report(y, p, bins = 10, lang = "es")
cal$message
cal$bins
plot_calibration(cal, lang = "es")
```

### 9) Recomendación de uso en un proyecto real
1. Entrenar cualquier modelo que devuelva probabilidades (`p_hat`).
2. Usar un **conjunto de Validación** (nunca el de Train) para buscar el umbral óptimo.
3. Definir costes/beneficios reales hablando con el equipo de negocio.
4. Calcular `opt_threshold()` y documentar el umbral elegido.
5. Aplicar ese umbral exacto al **conjunto de Test** y al pase a Producción.

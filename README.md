# autoThresholdR 🎯

🇪🇸 **[Versión en Español abajo]**

---

## 🇬🇧 English

### Description
`autoThresholdR` is an R package designed to help you **find the optimal decision threshold** in binary classification problems (yes/no decisions) when your model outputs **probabilities**.

When you build a Machine Learning model (e.g., to predict if a customer will default), the model gives you a probability (e.g., 85% risk). You need a "threshold" to make a final decision (e.g., "If risk > 30%, block loan"). 

**Why is the default `0.5` threshold a bad idea?**
1. Classes might be heavily imbalanced.
2. Errors have different business costs (Missing a fraudster costs much more than annoying a good customer).

Instead of guessing, this package calculates the exact threshold that **maximizes your business profit** or optimizes a specific statistical metric.

### 1. Basic Concepts
In binary classification, every prediction falls into one of four buckets:
* **TP (True Positive):** Predicted positive, and it was positive (Hit).
* **FP (False Positive):** Predicted positive, but it was negative (False alarm).
* **FN (False Negative):** Predicted negative, but it was positive (Missed detection).
* **TN (True Negative):** Predicted negative, and it was negative (Hit).

*Rule of thumb:* If the cost of a False Negative is very high, you need a **lower threshold** to catch more positives.

### 2. Installation
Run this in your R console:
```r
install.packages("remotes")
remotes::install_github("YOURUSERNAME/autoThresholdR")
library(autoThresholdR)
```

### 3. The Core Function: `opt_threshold()`
This is the main engine. You feed it your model's predictions and your business costs (or desired metrics), and it returns the best possible threshold.

#### Arguments Dictionary (What goes inside the parentheses)
* **`y_true`**: The actual reality. A list of 1s and 0s indicating what actually happened (e.g., `1` = defaulted, `0` = paid).
* **`p_hat`**: The probabilities previously calculated by your ML model (e.g., `0.85`, `0.12`). "p" stands for probability, and "hat" means "estimated".
* **`method`**: The rule to find the threshold (`"maximize_profit"`, `"maximize_f1"`, `"maximize_fbeta"`, or `"max_recall_at_precision"`).
* **`gain_tp`** (Gain for True Positive): Money made/saved if you correctly detect a positive case.
* **`cost_fp`** (Cost of False Positive): Money lost if you trigger a false alarm.
* **`cost_fn`** (Cost of False Negative): Money lost if you miss a positive case.
* **`cost_tn`** (Cost of True Negative): Usually `0`.

### 4. Understanding the Output and the `$` Symbol
When `opt_threshold()` finishes, it returns a "box" full of results. We usually save this box in a variable called **`res`** (short for *result*).

The dollar sign (**`$`**) is the key used in R to open that box and extract a specific piece of information:
* `res$threshold_opt`: Extracts just the optimal threshold number.
* `res$expected_profit`: Extracts the maximum money you will make/save.
* `res$confusion`: Extracts the breakdown of TP/FP/FN/TN.

### 5. Full Business Example (Profit Optimization)
```r
library(autoThresholdR)

# We use our function and save the output box in 'res'
res <- opt_threshold(
  y_true = actual_customers,         
  p_hat = model_probabilities,       
  
  # Business costs
  gain_tp = 100, cost_fp = 20, cost_fn = 120, cost_tn = 0,
  
  method = "maximize_profit",        
  lang = "en"                        
)

# We ask R to show us specific items inside 'res'
print(res$threshold_opt)     # Prints the exact threshold to use
print(res$expected_profit)   # Prints how much money it generates
```
**Profit Curve:** You can plot how the profit changes depending on the threshold.
```r
plot_profit_curve(res$curve, lang = "en")
```

### 6. Other Optimization Methods (Statistical Metrics)

**A) Maximize F1-Score**
Used when costs are unknown and you want a perfect technical balance. F1 is the **harmonic mean** between Precision and Recall.
* *Precision:* Out of all predicted positives, how many were real?
* *Recall:* Out of all real positives, how many did I find?
* **Formula:** `F1 = 2 * (Precision * Recall) / (Precision + Recall)`
```r
res_f1 <- opt_threshold(y_true, p_hat, method = "maximize_f1", lang = "en")
```

**B) Maximize F-beta Score**
A generalized version of F1 that allows you to prioritize Recall or Precision using a `beta` multiplier.
* *β = 1* → Same as F1 (balance).
* *β > 1* → Prioritizes RECALL (e.g., `beta = 2`).
* *β < 1* → Prioritizes PRECISION (e.g., `beta = 0.5`).
```r
res_fbeta <- opt_threshold(y_true, p_hat, method = "maximize_fbeta", beta = 2, lang = "en")
```

**C) Maximum Recall at Minimum Precision**
Example: *"I want to catch as many positives as possible, but my precision cannot drop below 90%."*
```r
res_rp <- opt_threshold(y_true, p_hat, method = "max_recall_at_precision", min_precision = 0.90, lang = "en")
```

#### Methods Summary
| Method | When to use it |
|---|---|
| `maximize_profit` | When you know real-world business costs/benefits. |
| `maximize_f1` | When costs are unknown and you want a balanced metric. |
| `maximize_fbeta` | When you explicitly need to lean towards recall or precision. |
| `max_recall_at_precision` | When there are strict regulatory or commercial constraints. |

### 7. Calibration Report
If a model is well-calibrated, the average predicted probability should match the actual event frequency.
```r
cal <- calibration_report(y_true, p_hat, bins = 10, lang = "en")
plot_calibration(cal, lang = "en")
```

---

## 🇪🇸 Español

### Descripción
`autoThresholdR` es un paquete de R diseñado para ayudarte a **encontrar el umbral de decisión óptimo** en problemas de clasificación binaria (decisiones de sí/no) cuando tu modelo devuelve **probabilidades**.

Cuando creas un modelo de Machine Learning (ej: predecir si un cliente será moroso), el modelo te da una probabilidad (ej: 85% de riesgo). Necesitas un "umbral" para tomar la decisión final (ej: "Si el riesgo es > 30%, denegar el crédito").

**¿Por qué usar `0.5` por defecto es mala idea?**
1. Las clases suelen estar desbalanceadas (hay pocos morosos comparados con los buenos clientes).
2. Los errores no cuestan lo mismo (No detectar a un moroso cuesta mucho más dinero que molestar a un cliente sano).

En lugar de adivinar, este paquete calcula el umbral exacto que **maximiza tu beneficio económico** u optimiza una métrica estadística concreta.

### 1. Conceptos Básicos
En clasificación binaria, toda predicción cae en una de estas cuatro cajas:
* **TP (True Positive):** Predigo positivo y era positivo (Acierto).
* **FP (False Positive):** Predigo positivo pero era negativo (Falsa alarma).
* **FN (False Negative):** Predigo negativo pero era positivo (Se me escapa un positivo).
* **TN (True Negative):** Predigo negativo y era negativo (Acierto).

*Regla general:* Si el coste de un Falso Negativo (FN) es muy alto, te conviene un **umbral más bajo** para cazar más positivos, aunque suban las falsas alarmas.

### 2. Instalación
Ejecuta esto en tu consola de R:
```r
install.packages("remotes")
remotes::install_github("TUUSUARIO/autoThresholdR")
library(autoThresholdR)
```

### 3. La Función Principal: `opt_threshold()`
Este es el motor del paquete. Le introduces las predicciones de tu modelo y tus costes de negocio (o métricas deseadas), y te devuelve el mejor umbral posible.

#### Diccionario de Parámetros (Lo que va dentro de los paréntesis)
* **`y_true`**: La realidad. Una lista de 1s y 0s que indica lo que pasó de verdad (ej: `1` = moroso, `0` = pagó).
* **`p_hat`**: Las probabilidades calculadas por tu modelo previamente (ej: `0.85`, `0.12`). La "p" significa probabilidad, y "hat" (sombrero) significa "estimado" en estadística.
* **`method`**: La regla para elegir el umbral (`"maximize_profit"`, `"maximize_f1"`, `"maximize_fbeta"`, o `"max_recall_at_precision"`).
* **`gain_tp`** (Ganancia de True Positive): Cuánto dinero ganas/ahorras si detectas correctamente un positivo.
* **`cost_fp`** (Coste de False Positive): Cuánto dinero pierdes si lanzas una falsa alarma.
* **`cost_fn`** (Coste de False Negative): Cuánto dinero pierdes si se te escapa un positivo.
* **`cost_tn`** (Coste de True Negative): Normalmente es `0`.

### 4. Entendiendo el Resultado y el Símbolo del Dólar (`$`)
Cuando `opt_threshold()` termina sus cálculos, devuelve una "caja" llena de resultados. En R, guardamos esa caja en una variable llamada **`res`** (abreviatura de *resultado*).

El símbolo del dólar (**`$`**) es la llave que usamos en R para abrir esa caja y sacar un dato concreto:
* `res$threshold_opt`: Extrae únicamente el número del umbral óptimo.
* `res$expected_profit`: Extrae el dinero máximo que vas a ganar/ahorrar.
* `res$confusion`: Extrae la tabla resumen de TP/FP/FN/TN.

### 5. Ejemplo Completo de Negocio (Maximizar Dinero)
```r
library(autoThresholdR)

# Usamos la función y guardamos la caja de resultados en 'res'
res <- opt_threshold(
  y_true = clientes_reales,          
  p_hat = probabilidades_modelo,     
  
  # Costes de negocio
  gain_tp = 100, cost_fp = 20, cost_fn = 120, cost_tn = 0,
  
  method = "maximize_profit",        
  lang = "es"                        
)

# Le pedimos a R que nos enseñe cosas concretas de 'res'
print(res$threshold_opt)     # Imprime el umbral exacto que debes usar
print(res$expected_profit)   # Imprime cuánto dinero genera ese umbral
```
**Curva de Beneficio:** Puedes ver cómo cambia tu dinero dependiendo del umbral.
```r
plot_profit_curve(res$curve, lang = "es")
```

### 6. Otros Modos de Optimización (Métricas Estadísticas)

**A) Maximizar F1-Score**
Útil cuando no conoces los costes reales y quieres un equilibrio técnico perfecto. F1 es la **media armónica** entre Precision y Recall.
* *Precision:* De todos los que predije como positivos, ¿cuántos lo eran de verdad?
* *Recall:* De todos los positivos reales que existían, ¿cuántos logré encontrar?
* **Fórmula:** `F1 = 2 * (Precision * Recall) / (Precision + Recall)`
```r
res_f1 <- opt_threshold(y_true, p_hat, method = "maximize_f1", lang = "es")
```

**B) Maximizar F-beta Score**
Una versión generalizada de F1 que te permite priorizar explícitamente el Recall o la Precisión usando el multiplicador `beta`.
* *β = 1* → Igual que F1 (equilibrio).
* *β > 1* → Prioriza RECALL (ej: `beta = 2`, útil en medicina o fraude).
* *β < 1* → Prioriza PRECISION (ej: `beta = 0.5`).
```r
res_fbeta <- opt_threshold(y_true, p_hat, method = "maximize_fbeta", beta = 2, lang = "es")
```

**C) Máximo Recall con Precisión Mínima**
Ejemplo: *"Quiero detectar el máximo número de positivos posibles, pero no puedo permitirme que mi precisión caiga por debajo del 90%".*
```r
res_rp <- opt_threshold(y_true, p_hat, method = "max_recall_at_precision", min_precision = 0.90, lang = "es")
```

#### Resumen de Métodos
| Método | Cuándo usarlo |
|---|---|
| `maximize_profit` | Cuando conoces los costes/beneficios reales en euros/dólares. |
| `maximize_f1` | Cuando no hay costes claros y buscas un equilibrio matemático. |
| `maximize_fbeta` | Cuando el negocio te pide orientar el modelo a recall o a precision. |
| `max_recall_at_precision` | Cuando tienes restricciones normativas o comerciales estrictas. |

### 7. Informe de Calibración
Si el modelo está bien calibrado, la probabilidad media predicha debería parecerse mucho a la frecuencia real del evento.
```r
cal <- calibration_report(y_true, p_hat, bins = 10, lang = "es")
plot_calibration(cal, lang = "es")
```

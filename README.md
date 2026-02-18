# autoThresholdR

`autoThresholdR` es un paquete en R para **elegir el umbral de decisión óptimo** en problemas de clasificación binaria (sí/no) cuando tu modelo devuelve **probabilidades**.  
En vez de usar el típico umbral `0.5` “porque sí”, este paquete te ayuda a elegir un umbral **justificado**:

- por **valor de negocio** (costes/beneficios),
- o por métricas clásicas (F1 / F-beta / recall con precisión mínima).

Además, incluye una **curva de ganancia vs. umbral** y un mini **informe de calibración**.

---

## 1) ¿Para qué sirve este paquete?

Cuando entrenas un modelo de clasificación (fraude, impago, churn, enfermedad…), lo habitual es obtener una probabilidad:

- `p_hat = 0.83` → “83% de probabilidad de positivo”
- `p_hat = 0.12` → “12% de probabilidad de positivo”

Pero en la vida real hay que tomar una decisión:

- ¿Actúo? (sí/no)
- ¿Llamo al cliente? (sí/no)
- ¿Bloqueo la operación? (sí/no)

Para convertir probabilidades en sí/no necesitas un **umbral**:

- si `p_hat >= umbral` → predigo “positivo”
- si `p_hat < umbral` → predigo “negativo”

### Problema
Usar `0.5` como umbral por defecto suele ser mala idea, porque:

- Las clases pueden estar desbalanceadas (pocos positivos).
- Los errores no cuestan lo mismo:
  - Un **falso negativo** (no detectar fraude) puede costar mucho.
  - Un **falso positivo** (bloquear un cliente sano) también tiene coste.
- En negocio, lo correcto es optimizar la decisión con un criterio económico.

### Solución
`autoThresholdR` prueba un conjunto de umbrales (0.01…0.99), calcula qué pasa con cada uno (TP/FP/FN/TN) y elige el umbral óptimo según el criterio que elijas.

---

## 2) ¿Qué valor aporta (por qué es útil)?

**Para negocio / cliente:**
- Permite elegir el umbral que **maximiza la ganancia esperada** según costes/beneficios reales.
- Da una explicación clara: “usamos este umbral porque es el que más dinero ahorra / más beneficio genera”.
- Genera una gráfica fácil de presentar: **ganancia vs. umbral**.

**Para data science / ML:**
- Evita decisiones arbitrarias (0.5).
- Permite optimizar umbral por:
  - **F1** (equilibrio precision/recall),
  - **F-beta** (priorizar recall),
  - **máximo recall** cumpliendo una **precisión mínima**.

---

## 3) Conceptos básicos

En clasificación binaria:

- **TP** (True Positive): predigo positivo y era positivo (acierto).
- **FP** (False Positive): predigo positivo pero era negativo (falsa alarma).
- **FN** (False Negative): predigo negativo pero era positivo (se me escapa un positivo).
- **TN** (True Negative): predigo negativo y era negativo (acierto).

Si el coste de FN es alto, conviene umbral más bajo (detectas más positivos, aunque suban FP).  
Si el coste de FP es alto, conviene umbral más alto (menos falsas alarmas, aunque se te escapen positivos).

---

## 4) Instalación

### Opción A: instalar desde GitHub 
```r
install.packages("remotes")
remotes::install_github("TUUSUARIO/autoThresholdR")
library(autoThresholdR)

### Opción B: instalar en local

Dentro del proyecto del paquete en RStudio:

install.packages(c("devtools","roxygen2","testthat","ggplot2"))
devtools::document()
devtools::install()
library(autoThresholdR)

## 5) Ejemplo de uso

Este ejemplo crea datos simulados (para que cualquiera pueda ejecutarlo) y calcula el umbral óptimo por negocio:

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

### ¿Cómo interpretar el resultado?

threshold_opt es el umbral recomendado.

Si el umbral sale bajo (por ejemplo 0.04), suele ser porque los falsos negativos son muy caros y conviene “ser agresivo” detectando positivos.

expected_profit es la ganancia esperada con ese umbral (según tus costes/beneficios).

confusion muestra TP/FP/FN/TN para ese umbral.

metrics_at_opt muestra precisión, recall y F1 en ese umbral.

## 6) Curva de ganancia (para decidir y presentar)

La curva muestra cómo cambia la ganancia al variar el umbral:

plot_profit_curve(res$curve, lang = "es")

En la gráfica:

Eje X: umbral

Eje Y: ganancia

El máximo de la curva corresponde al umbral óptimo (si optimizas por ganancia).

## 7) Otros modos de optimización (métricas)

 A) Maximizar F1

res_f1 <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "maximize_f1",
  lang = "es"
)
res_f1$threshold_opt

F1 es el equilibrio entre:

Precision → de lo que predigo como positivo, ¿cuántos son realmente positivos?

Recall → de todos los positivos reales, ¿cuántos detecto?

F1 = 2 * (Precision * Recall) / (Precision + Recall)

Es la media armónica.

B) Maximizar F-beta (beta>1 prioriza recall)

 res_f2 <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "maximize_fbeta",
  beta = 2,
  lang = "es"
)
res_f2$threshold_opt

F-beta es una versión generalizada:

Fβ = (1+β²) * (Precision * Recall) / (β² * Precision + Recall)

¿Qué hace beta?

β = 1 → F1 (equilibrio)

β > 1 → prioriza RECALL

β < 1 → prioriza PRECISION

C) Máximo recall con precisión mínima

Ejemplo:

“Quiero detectar el máximo número de positivos, pero no quiero que la precisión baje de 90%”.

res_rp <- opt_threshold(
  y_true = y, p_hat = p,
  gain_tp = 1, cost_fp = 0, cost_fn = 0, cost_tn = 0,
  method = "max_recall_at_precision",
  min_precision = 0.90,
  lang = "es"
)
res_rp$threshold_opt

Resumen métodos 
Método	                Cuándo usarlo
maximize_profit	        Cuando conocemos costes reales
maximize_f1	        Cuando no conocemos costes y queremos equilibrio
maximize_fbeta	        Cuando preferimos recall o precision
max_recall_at_precision	Cuando hay restricciones regulatorias o comerciales

## 8) Informe de calibración (comprobación rápida)

Si el modelo está bien calibrado, la probabilidad media predicha debería parecerse a la frecuencia real.

cal <- calibration_report(y, p, bins = 10, lang = "es")
cal$message
cal$bins
plot_calibration(cal, lang = "es")

## 9) Recomendación de uso en un proyecto real

1. Entrenar cualquier modelo que devuelva probabilidades (p_hat).

2. Usar un conjunto de validación (no el train) para buscar el umbral.

3. Definir costes/beneficios reales con el negocio.

4. Calcular opt_threshold() y documenta el umbral elegido.

5. Aplicar ese umbral al conjunto de test y a producción.





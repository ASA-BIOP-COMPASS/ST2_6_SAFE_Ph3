# Synergy Area with FDR-controlled Evaluation (SAFE) to Robustly Assess Safety Profile in Phase 3 Clinical Trials
Authors: Tianyu Zhan, Yabing Mai, Yihua Gu, Thao Doan and Xun Chen

## 1. The Motivating Question:
A comprehensive and accurate assessment of safety is much more complicated than the evaluation of efficacy, not just because of the relatively large number of adverse event (AE) terms. A specific reported AE comes with extensive additional information, such as severity, seriousness or not, causality to the study drug, action taken for the study drug, related laboratory values, and narratives. A standard approach is to generate some relevant standard summaries (e.g., incidence rates, exposure-adjusted rates, listings, narratives), and then conduct a detailed clinical review on the totality of data. It is of a great interest to provide quantitative assistance for the heavy, tedious, and even subjective manual review.

## 2. Introduction to this Computational Method:

Some quantitative methods are available to control the false positive error rate and incorporate domain knowledge. Another strategy is Synergy Area with False Discovery Rate (FDR)-controlled Evaluation (SAFE; Zhan et al., 2026). A new feature of the framework is that it relies on substantial evidence to draw robust safety conclusions. Multiple clinically correlated findings are stronger evidence than a single finding, even if the latter is extremely significant after multiplicity adjustment. This philosophy is well-accepted and commonly used in clinical practice. For example, the diagnosis of a heart attack is based on several symptoms and biomarkers (Daubert and Jeremias, 2010). 

## 3. Illustration of this Computational Method:

### 3.1. A two-Layer Structure:

Suppose that there are $m$ Synergy Areas (SAs) of interest, which are denoted as $SA_1$, $SA_2$, ..., $SA_m$. Its specific choice is flexible, and depends on the clinical interpretation of the safety profile. For example, one may use the System Organ Class (SOC), which is the highest level of adverse event (AE) coding terms in MedDRA (Medical Dictionary for Regulatory Activities), or the high-level group term in MedDRA. Some other candidate classifications are: the severity scale of AE, causality of AE to the study drug, corresponding action taken with the study drug, etc. Within each $SA_i$ ($i = 1, ..., m$), we have $n_i$ AE variables $V_{i, 1}$, $V_{i, 2}$, ..., $V_{i, n_i}$. 

The following figure provides a graphical diagram of this two-layer SAFE framework to assess the safety profile. In this particular example, we have a total of $m = 3$ SAs in the top layer. At the bottom, we have $n_1 = 3$, $n_2 = 4$, and $n_3 = 3$ AE variables within $SA_1$, $SA_2$ and $SA_3$, respectively. 

![Alt text for accessibility](1_figure/diagram.jpg)
*Figure 1: Diagram of SAFE.*

### 3.2. The Algorithm of SAFE:

The following algorithm streamlines the process of evaluating all SAs to check for potential safety concerns. Step 1 implements the procedure of the first layer to provide adjustment within each SA. Next, Step 2 implements the second layer to control FDR across all SAs. Finally, Step 3 conducts a decision-making process to evaluate whether a specific SA has any safety findings. 

1. For each $SA_i$, $i = 1, ..., m$, do
	1. Compute the raw $p$-value $p_{i, j}$ for each AE variable $j$ within this $SA_i$ ($j = 1, ..., n_i$).
	2. Compute the adjusted $p$-values $\left({\widetilde{p}}\_{i, 1}, {\widetilde{p}}\_{i, 2}, ..., {\widetilde{p}}\_{i, n_i}\right)$ from $n_i$ raw $p$-values based on the Holm procedure.
	3. Sort adjusted $p$-values in ascending order, and assign the second smallest adjusted $p$-value to $\breve{p}\_i$ as $\breve{p}\_i = \widetilde{p}^{(2)}\_{i}$. \
End
2. Compute $q$-values $\left({q}\_{1}, {q}\_{2}, ..., {q}\_{m}\right)$ from $\left(\breve{p}\_{1}, \breve{p}\_{2}, ..., \breve{p}\_{m}\right)$ from all $m$ SAs based on Benjamini-Hochberg (BH) or Benjamini-Yekutieli (BY) procedure.   
3. Declare that an $SA\_i$ ($i = 1, ..., m$) has safety signals, if ${q}\_{i} \leq \alpha$.  

## 4. A Case Study:

### 4.1. Setup:
In this hypothetical case study, we consider a two-group Phase 3 clinical trial with 700 patients per group to evaluate the efficacy and safety of a treatment versus placebo. The number of SAs $m$ is set to $20$, and the number of AE variables $n$ within each SA is $10$. The nominal level for FDR control is set to $\alpha = 5\%$. we assume that two AE terms within $SA_1$ and one AE term within $SA_2$ have a much higher incidence in the treatment group than in the placebo group. We regard at least two AEs with significant findings within an SA as substantial evidence for that SA.  

### 4.2. Results:
The figures below present results from the first layer and the second layer of SAFE, respectively. The adjusted p-value of $SA_1$ from the first layer is $\breve{p}\_1 = 0.00085$, and the corresponding $q_1$ from the second layer is $0.017$, which is smaller than $\alpha = 5%$. These results indicate that SAFE identifies potential safety concerns in $SA_1$ based on substantial evidence. Additional medical review can be prioritized and tailored to this SA to confirm the findings. 

![Alt text for accessibility](1_figure/1_layer_plot.png)
*Figure 1: Results from the first layer of SAFE.*

![Alt text for accessibility](1_figure/2_layer_plot.png)
*Figure 1: Results from the second layer of SAFE.*

## Reference:

Zhan, T., Mai, Y., Gu, Y., Doan, T., & Chen, X. (2026). Synergy Area With FDR‐Controlled Evaluation (SAFE) to Robustly Assess Safety Profile in Clinical Trials. Statistics in Medicine, 45(10-12), e70592.

Daubert, M. A., & Jeremias, A. (2010). The utility of troponin measurement to detect myocardial infarction: review of the current findings. Vascular health and risk management, 691-699.

















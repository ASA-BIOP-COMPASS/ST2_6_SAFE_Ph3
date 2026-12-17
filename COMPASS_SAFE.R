
setwd("C:/Users/zhantx/OneDrive - AbbVie Inc (O365)/TZ/collaborations/_18_ASA/1_COMPASS/6_GitHub/3_ST2_6/")
library(dplyr)
library(ggplot2)
library(stringr)
library(latex2exp)
library(ggtext)
library(tidyr)

alpha = 0.05

#################################################
set.seed(1)
nAB = 700
data.1.wide = data.frame(
  "AEBODSYS" = paste0("SA_", rep(1:20, each = 10)),
  "AEHLT" = paste0("AE_", 1:200),
  "A" = rbinom(200, nAB, 0.2),
  "B" = rbinom(200, nAB, 0.2),
  "nA" = nAB,
  "nB" = nAB,
  "pval" = NA
  )

data.1.wide$B[1] = min(nAB, data.1.wide$B[1] + 55)
data.1.wide$B[2] = min(nAB, data.1.wide$B[2] + 60)

data.1.wide$B[11] = min(nAB, data.1.wide$B[11] + 58)

for (i in 1:(dim(data.1.wide)[1])){
  data.1.wide$pval[i] = prop.test(x = 
                        c(data.1.wide$A[i], data.1.wide$B[i]),
                          n = c(data.1.wide$nA[i], data.1.wide$nB[i]),
                                alternative = "less",
                                # alternative = "two.sided",
                                correct=FALSE)$p.value
}

#### Bonferroni corrected
data.1.wide$padj.bon = p.adjust(data.1.wide$pval, method = "holm")

#### BH corrected
data.1.wide$padj.BH = p.adjust(data.1.wide$pval, method = "BH")

data.sort = data.1.wide
#### proposed method
data.sort$AEBODSYS.num = as.numeric(factor(data.sort$AEBODSYS,
          levels = unique(str_sort(data.sort$AEBODSYS, numeric = TRUE))))
n.level = length(unique(data.sort$AEBODSYS))
data.sort$pval.holm = NA
data.sort$padj.SA = data.sort$padj.SAFE = NA

p.level.vec = rep(NA, n.level)
for (i in 1:n.level){
  p.val.temp = data.sort$pval[data.sort$AEBODSYS.num==i]
  p.val.adj.temp = p.adjust(p.val.temp, method = "holm")
  
  data.sort$pval.holm[data.sort$AEBODSYS.num==i] = p.val.adj.temp
  
  p.second.index = order(p.val.temp)[2]
  p.sec.adj = p.val.adj.temp[p.second.index]
  
  # p.sec.adj = pmin(1, p.second*length(p.val.temp))
  
  if (is.na(p.sec.adj)) p.sec.adj=1
  # print(p.sec.adj)
  p.level.vec[i] = p.sec.adj
}

p.level.adj.vec = p.adjust(p.level.vec, method = "BH")

for (i in 1:n.level){
  data.sort$padj.SA[data.sort$AEBODSYS.num==i] = p.level.vec[i]
  data.sort$padj.SAFE[data.sort$AEBODSYS.num==i] = p.level.adj.vec[i]
}

data.summary = data.frame(data.sort[(data.sort$padj.SA<=alpha)&
                           (data.sort$pval.holm<=data.sort$padj.SA),])

print(sum(data.sort$padj.bon<=alpha))
print(sum(data.sort$padj.BH<=alpha))
print(sum(p.level.adj.vec<=alpha))

data.summary.out = data.summary[, c("AEBODSYS", "AEHLT", 
                                    "A", "nA", "B", "nB", "pval.holm")]



# stop("a")

###### plot
data.plot = data.sort
data.plot$pval = log(data.sort$pval.holm, base = 10)

data.plot$AEBODSYS = (factor(data.plot$AEBODSYS,
              levels = unique(str_sort(data.plot$AEBODSYS, numeric = TRUE))))

data.plot.short <- data.plot %>%
  group_by(AEBODSYS) %>%
  summarise(smallest = min(pval),
            second_smallest = sort(unique(pval))[2],
            .groups = "drop")
data.plot.short$second_smallest[is.na(data.plot.short$second_smallest)] = 0
data.plot.short$q = p.level.adj.vec

data.plot.final = data.frame(
  "AEBODSYS" = rep(data.plot.short$AEBODSYS, 2),
  "val" = c(data.plot.short$smallest, data.plot.short$second_smallest),
  "Category" = rep(c("The Smallest Value", "The Second Smallest Value"), 
              each = dim(data.plot.short)[1])
)
data.plot.final$Category = factor(data.plot.final$Category, 
                             levels = c("The Smallest Value", 
                                        "The Second Smallest Value"))
  

png("1_figure/1_layer_plot.png", width = 2000, height = 900)  
print(
  ggplot(data.plot.final, aes(x=AEBODSYS, y=val, shape = Category)) + 
    geom_point(
                 size = 6) + 
    theme(axis.text.x = element_text(angle = 90, hjust = 0.5, vjust = 0.5))+
    scale_shape_manual(values = c(17, 19)) + 
    labs(x = "System Organ Class (SOC)", 
         y = TeX("$Log_{10}$($\\tilde{p}$)")) + 

    scale_y_continuous(breaks = c(-5, -4, -3, -2, -1, 0), 
                       limits = c(-5, 0)) + 
    scale_x_discrete(labels = function(x) str_wrap(x, width = 30)) + # Adjust 'width' as needed
    theme(
      legend.position = "bottom",
      legend.title = element_text(size = 30),
      legend.text = element_text(size = 30),
      axis.text.x = element_text(size = 25),
      axis.text.y = element_text(size = 30),
      axis.title.x = element_text(size = 30), 
      axis.title.y = element_text(size = 30)
    )
)
dev.off()

data.plot.short$Category = "Not Significant"
data.plot.short$Category[data.plot.short$q<=alpha] = "Significant"
data.plot.short$Category = factor(data.plot.short$Category, 
                                  levels = c("Significant", 
                                             "Not Significant"))


png("1_figure/2_layer_plot.png", width = 1600, height = 1000)  
print(
  ggplot(data.plot.short, aes(x=AEBODSYS, y=q, shape = Category)) + 
    geom_point(
      size = 6) + 
    theme(axis.text.x = element_text(angle = 90, hjust = 0.5, vjust = 0.5))+
    scale_shape_manual(values = c(17, 19)) + 
    labs(x = "System Organ Class (SOC)", 
         y = "q") + 
    geom_hline(yintercept = alpha, color = "black", linetype = "dashed", size = 1.5) +
    annotate("text", x = 19, y = alpha, label = TeX("$\\alpha=5$%"), size = 12,
             color = "black", vjust = 1.2)+
    scale_y_continuous(breaks = c(0, 0.2, 0.4, 0.6, 0.8, 1), limits = c(0, 1)) + 
    scale_x_discrete(labels = function(x) str_wrap(x, width = 30)) + # Adjust 'width' as needed
    theme(
      legend.position = "bottom",
      legend.title = element_text(size = 30),
      legend.text = element_text(size = 30),
      axis.text.x = element_text(size = 25),
      axis.text.y = element_text(size = 30),
      axis.title.x = element_text(size = 30), 
      axis.title.y = element_text(size = 30)
    )
)
dev.off()









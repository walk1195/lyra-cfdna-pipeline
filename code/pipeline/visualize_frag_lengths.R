
# --- unadapted code --- TODO

library(tidyverse)

files <- list.files("frag_lengths/", pattern = "\\.tsv$", full.names = TRUE)

df <- map_dfr(files, ~ read_tsv(.x, col_names = c("length", "count"),
                                show_col_types = FALSE) %>%
                mutate(sample = tools::file_path_sans_ext(basename(.x)))) %>%
  group_by(sample) %>%
  mutate(prop = count / sum(count)) %>%
  ungroup()

# Join your metadata (sample, group)
# df <- left_join(df, meta, by = "sample")

# Overlaid densities
ggplot(df, aes(length, prop, group = sample)) +
  geom_line(alpha = 0.3) +
  coord_cartesian(xlim = c(40, 300)) +
  theme_bw()

# Heatmap (complete missing lengths as 0 first)
mat <- df %>%
  complete(sample, length = 40:300, fill = list(count = 0, prop = 0)) %>%
  select(sample, length, prop) %>%
  pivot_wider(names_from = length, values_from = prop) %>%
  column_to_rownames("sample") %>%
  as.matrix()

pheatmap::pheatmap(mat, cluster_cols = FALSE, show_colnames = FALSE)

# PCA
pca <- prcomp(mat, scale. = FALSE)
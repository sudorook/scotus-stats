#!/usr/bin/env Rscript

# SPDX-FileCopyrightText: 2024 sudorook <daemon@nullcodon.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This program is free software: you can redistribute it and/or modify it
# under the terms of the GNU General Public License as published by the Free
# Software Foundation, either version 3 of the License, or (at your option)
# any later version.
#
# This program is distributed in the hope that it will be useful, but
# WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
# or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License
# for more details.
#
# You should have received a copy of the GNU General Public License along
# with this program. If not, see <https://www.gnu.org/licenses/>.

library(tidyverse)
set.seed(142857)

data_df <- read_csv("justicesdata2022.csv")

court_df <- data_df %>% filter(str_detect(data_df$success, "^1."))
head(court_df)

# age at departure from the court vs date of departure
court_df %>%
  filter(!str_detect(court_df$datesere, "^999")) %>%
  mutate(
    datesere_date = as.Date(datesere, format = "%m/%d/%Y"),
    agedep_int = as.integer(agedep)
  ) %>%
  ggplot(aes(x = datesere_date, y = agedep_int)) +
  geom_point() +
  geom_smooth() +
  xlab("date of departure") +
  ylab("age at departure")

# age at nomination vs year of appointment
court_df %>%
  filter(!str_detect(court_df$dateserb, "^999")) %>%
  mutate(
    dateserb_date = as.Date(dateserb, format = "%m/%d/%Y"),
    agenom_int = as.integer(agenom)
  ) %>%
  ggplot(aes(x = dateserb_date, y = agenom_int)) +
  geom_point() +
  geom_smooth() +
  xlab("year of appointment") +
  ylab("age at appointment")

# length of tenure vs date of departure
tmp <- court_df %>%
  filter(
    !str_detect(court_df$datesere, "^999"),
    !str_detect(court_df$dateserb, "^999")
  ) %>%
  mutate(
    datesere_date = as.Date(datesere, format = "%m/%d/%Y"),
    dateserb_date = as.Date(dateserb, format = "%m/%d/%Y")
  )
tmp %>%
  ggplot(aes(x = datesere_date, y = datesere_date - dateserb_date)) +
  geom_point() +
  geom_smooth() +
  geom_point(data = tmp |> filter(!str_detect(tmp$reasdep, "^[1-3]\\.")), color = "red") +
  xlab("year of departure") +
  ylab("length of tenure (days)")


# length of tenure vs date of departure for justices that spent whole remaining career on court
court_df %>%
  filter(
    !str_detect(court_df$datesere, "^999"),
    !str_detect(court_df$dateserb, "^999"),
    str_detect(court_df$reasdep, "^[1-3]\\.")
  ) %>%
  mutate(
    datesere_date = as.Date(datesere, format = "%m/%d/%Y"),
    dateserb_date = as.Date(dateserb, format = "%m/%d/%Y")
  ) %>%
  ggplot(aes(x = datesere_date, y = datesere_date - dateserb_date)) +
  geom_point(aes(color = famjud)) +
  geom_smooth() +
  # geom_text(aes(label = name), vjust = "inwared", hjust = "inward", check_overlap = TRUE) +
  xlab("year of departure") +
  ylab("length of tenure (days)")


# 1. mean/median age of the court
# 2. mean/median length of tenure of court
# 3. proportion of Ivy League on court over time
# 4. proportion of trained lawyers (law school) over time
# 5. proportions of different family economic status
# 6. proportion with family tradition of judicial service
# 7. propotion by religion
# 8. proportion w/ military service
# 9. choropeth map for birth/childhood state

# number of children vs date of tenure start
court_df |>
  filter(
    !str_detect(court_df$child, "^999")
  ) |>
  mutate(child = if_else(child == "888. never married", 0, as.integer(child))) |>
  ggplot(aes(x = as.Date(dateserb, format = "%m/%d/%Y"), y = child)) +
  # ggplot(aes(x = as.Date(birdate, format = "%m/%d/%Y"), y = child)) +
  geom_point() +
  geom_smooth() +
  xlab("date of appointment") +
  ylab("# children")

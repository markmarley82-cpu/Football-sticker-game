# FCG League — real football match simulation calibration

25 December 2026. Reference for Claude and Mark. Documentation only: no game code changed. Keep this separate from the current release freeze until Mark authorises implementation. All rates refer to adult men's football, not a child playing the game. A missing value is NOT FOUND; never substitute zero. ESTIMATE positions are optional scenario templates, not observed league averages. Samples and provider definitions vary, so do not combine a rate from one source with counts from a different source as if identical.

## 1. Averages per team per match

**Source keys:** [FD](https://www.football-data.co.uk/englandm.php) = calculated from all league matches in 2021/22–2025/26; [NI](<https://www.finalwhistle.ie/soccer/nifl-premiership/?utm_source=chatgpt.com>) = 2025/26 league season including the split, excluding playoffs; [SM](<https://www.statmuse.com/fc/ask/premier-league-team-stats-2025-2026-home-and-away?utm_source=chatgpt.com>) = 2025/26 Premier League; [US](https://www.xgtables.io/understat-data/) = Understat 2021/22–2025/26; [11F](https://github.com/fm-devlab/11footy-dataset/releases/tag/11footy-2026-11-10) = 2025/26 Championship, 552 matches; [FF](https://footballfallout.com/england/league-one?season=25649) = Football Fallout 2025/26 including playoffs; [FB](https://futbor.com/league/england-national-league/stats/19/2025-26) = Futbor 2025/26, stats coverage not stated. Penalties means attempts, not awards. Pass accuracy is completed/attempted passes.

```csv
league,venue,base_matches,goals,shots,shots_on_target,possession_pct,passes_attempted,pass_accuracy_pct,corners,fouls,offsides,yellow_cards,red_cards,penalty_attempts,saves,source
Premier League,home,1900,1.597,14.159,4.872,50.75,441.09,83.06,5.637,10.568,1.589,1.761,0.057,0.149,2.709,"FD; SM possession/passes/accuracy/offsides; US penalties/saves"
Premier League,away,1900,1.329,11.711,4.121,49.22,430.53,82.41,4.696,10.941,1.511,2.030,0.058,0.106,3.202,"FD; SM possession/passes/accuracy/offsides; US penalties/saves"
Championship,home,2760,1.411,13.315,4.371,51.91,415.19,78.89,5.648,10.636,1.832,1.709,0.048,0.082,2.478,"FD; 11F possession/passes/accuracy/offsides/penalties/saves"
Championship,away,2760,1.124,10.736,3.582,48.09,386.64,77.21,4.543,11.139,1.821,2.051,0.064,0.071,3.069,"FD; 11F possession/passes/accuracy/offsides/penalties/saves"
League One,home,2760,1.441,12.963,4.367,51.26,NOT FOUND,NOT FOUND,5.464,10.918,1.92,1.700,0.061,NOT FOUND,NOT FOUND,"FD; FF possession; FB offsides"
League One,away,2760,1.171,10.897,3.645,48.74,NOT FOUND,NOT FOUND,4.625,11.530,1.88,1.975,0.076,NOT FOUND,NOT FOUND,"FD; FF possession; FB offsides"
League Two,home,2760,1.403,12.872,4.301,51.66,NOT FOUND,NOT FOUND,5.290,10.911,NOT FOUND,1.682,0.065,NOT FOUND,NOT FOUND,"FD; FF possession"
League Two,away,2760,1.169,10.982,3.665,48.34,NOT FOUND,NOT FOUND,4.534,11.715,NOT FOUND,1.981,0.086,NOT FOUND,NOT FOUND,"FD; FF possession"
National League,home,2714,1.549,12.94,NOT FOUND,51.24,NOT FOUND,NOT FOUND,5.50,10.94,1.85,1.700,0.070,NOT FOUND,NOT FOUND,"FD; FF shots/possession/corners; FB fouls/offsides"
National League,away,2714,1.269,11.02,NOT FOUND,48.76,NOT FOUND,NOT FOUND,4.61,11.07,1.82,1.897,0.094,NOT FOUND,NOT FOUND,"FD; FF shots/possession/corners; FB fouls/offsides"
Northern Irish Premiership,home,228,1.596,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,4.95,11.54,1.85,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,"NI goals; FB corners/fouls/offsides (coverage unspecified)"
Northern Irish Premiership,away,228,1.329,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,4.49,12.01,2.23,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,"NI goals; FB corners/fouls/offsides (coverage unspecified)"
```

Supplementary sources: StatMuse [home](<https://www.statmuse.com/fc/ask/possession-at-home-team-stats-premier-league-in-season-2025-26?utm_source=chatgpt.com>) and [away](https://www.statmuse.com/fc/ask/possession-away-team-stats-premier-league-in-season-2025-26); Football Fallout [League Two](https://footballfallout.com/england/league-two?season=25650), [National League](https://footballfallout.com/england/enterprise-national-league?season=25752); Futbor [League One](https://futbor.com/league/england-efl-league-one/stats/17/2025-26), [NIFL](https://futbor.com/league/northern-ireland-nifl-premiership/stats/1212/2025-26). NI shot figures conflict between providers, so I left them out.

## 2. Results and the 15 most common final scores

Calculated from FD and NI as in table 1. Each score cell is home-away:percentage of all matches; the list is not restricted to matches with those scores.

```csv
league,matches,home_win_pct,draw_pct,away_win_pct,score_1,score_2,score_3,score_4,score_5,score_6,score_7,score_8,score_9,score_10,score_11,score_12,score_13,score_14,score_15,source
Premier League,1900,44.16,23.89,31.95,1-1:11.05,2-1:8.42,1-0:8.21,0-1:6.79,2-0:6.74,1-2:6.63,2-2:6.53,0-2:5.42,0-0:5.21,3-1:5.16,3-0:4.68,1-3:2.79,0-3:2.68,3-2:2.68,2-3:2.26,FD
Championship,2760,43.55,26.05,30.40,1-1:12.90,1-0:10.98,2-1:10.00,0-1:8.77,1-2:7.75,0-0:7.43,2-0:7.25,0-2:5.07,2-2:4.78,3-0:3.99,3-1:3.91,1-3:2.54,3-2:2.14,4-0:1.81,2-3:1.78,FD
League One,2760,43.99,25.07,30.94,1-1:11.99,1-0:11.12,2-1:9.53,0-1:8.12,1-2:7.46,0-0:7.07,2-0:7.07,0-2:5.25,2-2:4.82,3-0:4.06,3-1:3.55,3-2:2.64,1-3:2.61,0-3:2.39,2-3:2.03,FD
League Two,2760,42.46,26.74,30.80,1-1:12.61,1-0:11.23,2-1:8.95,0-1:8.15,0-0:7.83,2-0:7.46,1-2:7.32,0-2:5.40,2-2:5.00,3-0:3.70,3-1:3.55,1-3:3.33,3-2:2.43,0-3:1.92,2-3:1.63,FD
National League,2714,43.18,25.20,31.61,1-1:12.64,1-0:9.10,2-1:8.55,0-1:7.30,1-2:7.30,2-0:6.71,0-0:5.93,0-2:5.71,2-2:5.27,3-1:3.83,3-0:3.65,3-2:3.35,1-3:2.98,0-3:2.36,2-3:2.17,FD
Northern Irish Premiership,228,46.49,17.54,35.96,1-0:9.65,2-1:9.21,1-1:8.77,2-0:8.77,0-2:7.89,1-2:7.89,0-1:5.26,3-1:5.26,0-0:4.39,0-3:3.95,2-2:3.95,1-4:3.07,2-3:2.63,3-0:2.63,4-0:2.63,NI
```

## 3. When goals happen

[Football Charts goal-timing dataset](https://huggingface.co/datasets/Damir81/football-charts-results-goal-timing), 2025/26, regular league matches. First-half added-time totals calculated using the halftime scores; second-half added time from minutes over 90. NI from [Playmakerstats goal timings](https://www.playmakerstats.com/edition/nifl-premiership-regular-phase-2025-26/202141/league-goals-stats) for the 33-round pre-split phase only.

```csv
league,season,matches_with_valid_timing,goals,minutes_0_15_pct,16_30_pct,31_45_pct,45_plus_pct,46_60_pct,61_75_pct,76_90_pct,90_plus_pct,source
Premier League,2025/26,380,1045,11.58,11.00,16.56,4.11,15.22,15.69,15.89,9.95,Football Charts
Championship,2025/26,552,1438,14.12,14.53,14.95,2.78,17.25,14.46,16.06,5.84,Football Charts
League One,2025/26,552,1452,12.95,14.60,13.91,2.27,17.70,17.36,14.05,7.16,Football Charts
League Two,2025/26,552,1423,13.00,12.93,14.27,4.01,15.32,17.01,15.18,8.29,Football Charts
National League,2025/26,551,1610,11.80,15.09,14.10,2.61,17.02,14.97,16.15,8.26,Football Charts
Northern Irish Premiership,2025/26,198,563,10.83,14.03,17.76,1.95,15.63,17.23,16.87,5.68,Playmakerstats
```

## 4. How goals happen

[Understat archived Premier League shots](https://www.xgtables.io/understat-data/), 1,900 matches, five full seasons 2021/22–2025/26. Counter-attacks are a subset of open play, not additional goals. Lower-league breakdowns were not verified.

```csv
league,goal_type,goals,percentage_of_all_goals,period,source
Premier League,Open play,3887,69.90,2021/22-2025/26,Understat
Premier League,Following a corner,737,13.25,2021/22-2025/26,Understat
Premier League,Direct free kick,78,1.40,2021/22-2025/26,Understat
Premier League,Crossed free kick,NOT FOUND,NOT FOUND,2021/22-2025/26,Understat
Premier League,Other set pieces including indirect free kicks,254,4.57,2021/22-2025/26,Understat
Premier League,Penalty,400,7.19,2021/22-2025/26,Understat
Premier League,Own goal,205,3.69,2021/22-2025/26,Understat
Premier League,Counter-attack or fast break,112,10.04,2024/25,Premier League Opta analysis
```

Counter-attacks reference: [Premier League 2024/25 analysis](https://www.premierleague.com/en/news/4323030), 112 of 1,115 goals. The crossed-free-kick category cannot be reliably isolated in Understat.

## 5. Chances and conversion

Same Understat dataset: 49,140 shots excluding own goals. Location estimates use normalized shot coordinates mapped to a standard 105 × 68 m pitch. Headers and penalties overlap the location categories; do not sum all five rows.

```csv
league,shot_category,attempts,goals,share_of_all_shots_pct,conversion_pct,status,source
Premier League,Six-yard box,4285,1152,8.72,26.88,ESTIMATE from shot coordinates,Understat
Premier League,Penalty area excluding six-yard box,27482,3422,55.93,12.45,ESTIMATE from shot coordinates includes penalties,Understat
Premier League,Outside penalty area,17373,782,35.35,4.50,ESTIMATE from shot coordinates,Understat
Premier League,Headers,8520,890,17.34,10.45,Calculated,Understat
Premier League,Penalties,484,400,0.98,82.64,Calculated,Understat
```

## 6. Strong vs weak

Calculated from actual FD and NI matches. Teams ranked before each match by season-to-date points per game, then goal difference and goals scored per game. Both must have played eight league matches. Rank gap is divided by the number of possible rank places: even ≤15%; slight >15–35%; much >35%; top vs bottom = top and bottom quartiles, put in their own category. W/D/L is from the higher-ranked side's perspective, home and away combined.

Goals and shots use the five English seasons or one NI season. Possession uses verified score-matched 2025/26 match-level samples from [FotMob FPL-Core-Insights archive](https://github.com/olbauday/FPL-Core-Insights) for PL and [11footy](https://github.com/fm-devlab/11footy-dataset/releases/tag/11footy-2026-11-10) for Championship. No possession figures assigned to unverified leagues.

```csv
league,strength_gap,matches,strong_win_pct,draw_pct,weak_win_pct,strong_goals,weak_goals,strong_shots,weak_shots,strong_possession_pct,weak_possession_pct,possession_sample_matches,source
Premier League,even,293,41.98,21.84,36.18,1.498,1.382,13.140,12.191,51.68,48.32,66,FD/FotMob archive
Premier League,slight,493,47.67,23.94,28.40,1.665,1.276,14.339,11.584,52.92,47.08,91,FD/FotMob archive
Premier League,much,528,52.08,25.19,22.73,1.822,1.106,15.561,10.572,56.97,43.03,105,FD/FotMob archive
Premier League,top_vs_bottom,184,70.65,20.65,8.70,2.315,0.842,17.549,8.266,62.11,37.89,38,FD/FotMob archive
Championship,even,572,40.56,24.65,34.79,1.313,1.170,12.194,11.526,50.70,49.30,120,FD/11F
Championship,slight,749,39.65,26.84,33.51,1.368,1.212,12.513,11.490,50.76,49.24,138,FD/11F
Championship,much,679,49.93,22.97,27.10,1.560,1.025,13.399,10.511,54.45,45.55,146,FD/11F
Championship,top_vs_bottom,277,49.10,26.35,24.55,1.462,0.884,14.123,10.061,56.20,43.80,51,FD/11F
League One,even,530,37.55,30.75,31.70,1.315,1.194,12.436,11.228,NOT FOUND,NOT FOUND,0,FD
League One,slight,762,45.80,24.54,29.66,1.488,1.156,12.945,10.993,NOT FOUND,NOT FOUND,0,FD
League One,much,688,53.34,23.26,23.40,1.651,1.042,13.782,10.183,NOT FOUND,NOT FOUND,0,FD
League One,top_vs_bottom,287,58.54,23.00,18.47,1.784,0.913,14.641,9.571,NOT FOUND,NOT FOUND,0,FD
League Two,even,583,37.39,26.42,36.19,1.307,1.262,11.909,11.662,NOT FOUND,NOT FOUND,0,FD
League Two,slight,739,40.32,27.88,31.80,1.373,1.177,12.774,11.020,NOT FOUND,NOT FOUND,0,FD
League Two,much,660,44.09,26.97,28.94,1.480,1.124,13.398,10.938,NOT FOUND,NOT FOUND,0,FD
League Two,top_vs_bottom,291,55.33,24.40,20.27,1.698,0.935,13.625,10.385,NOT FOUND,NOT FOUND,0,FD
National League,even,557,36.98,30.52,32.50,1.370,1.289,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,0,FD
National League,slight,732,45.77,26.64,27.60,1.608,1.223,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,0,FD
National League,much,666,54.20,20.87,24.92,1.754,1.120,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,0,FD
National League,top_vs_bottom,270,60.37,19.63,20.00,1.944,0.967,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,0,FD
Northern Irish Premiership,even,31,54.84,32.26,12.90,1.968,0.968,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,0,NI
Northern Irish Premiership,slight,58,41.38,27.59,31.03,1.586,1.241,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,0,NI
Northern Irish Premiership,much,68,57.35,13.24,29.41,1.853,1.118,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,0,NI
Northern Irish Premiership,top_vs_bottom,22,86.36,0.00,13.64,2.682,0.864,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,0,NI
```

The NI sample is much smaller and has more home games for the higher-ranked team in the even category (74.2%); don't hard-code its unusual even-match win rate.

## 7. Where players stand in a 4-4-2

Published Premier League averages for all six specific ball-location/possession conditions: **NOT FOUND**. The following are **ESTIMATE design presets**, not claimed league measurements. They use the requested 0–100 pitch coordinates and [FIFA's compact defensive organisation guidance](https://www.fifatrainingcentre.com/en/game/game-analysis/out-of-possession/team-organisation--out-of-possession-.php). Ball assumed central within each third; slide the whole block laterally towards the actual ball.

```csv
position,our_ball_own_third_x,our_ball_own_third_y,our_ball_midfield_x,our_ball_midfield_y,our_ball_attacking_third_x,our_ball_attacking_third_y,their_ball_our_third_x,their_ball_our_third_y,their_ball_midfield_x,their_ball_midfield_y,their_ball_their_third_x,their_ball_their_third_y,measured_PL_average,status
GK,8,50,14,50,23,50,4,50,11,50,18,50,NOT FOUND,ESTIMATE
LB,26,12,48,9,72,9,16,24,33,22,47,22,NOT FOUND,ESTIMATE
LCB,20,37,36,36,53,37,13,40,31,40,45,40,NOT FOUND,ESTIMATE
RCB,20,63,36,64,53,63,13,60,31,60,45,60,NOT FOUND,ESTIMATE
RB,26,88,48,91,72,91,16,76,33,78,47,78,NOT FOUND,ESTIMATE
LM,41,13,65,12,86,14,29,23,46,23,61,23,NOT FOUND,ESTIMATE
LCM,34,39,51,38,70,40,28,40,45,40,61,40,NOT FOUND,ESTIMATE
RCM,34,61,51,62,70,60,28,60,45,60,61,60,NOT FOUND,ESTIMATE
RM,41,87,65,88,86,86,29,77,46,77,61,77,NOT FOUND,ESTIMATE
LS,54,38,72,39,89,41,43,38,59,38,76,38,NOT FOUND,ESTIMATE
RS,54,62,72,61,89,59,43,62,59,62,76,62,NOT FOUND,ESTIMATE
```

## 8. Corner positions for all 22 players

Published Premier League all-player averages at corner delivery: **NOT FOUND**. An illustrative left-corner hybrid marking setup, labelled **ESTIMATE**, informed by [FIFA's analysis of corner defending](https://www.fifatrainingcentre.com/en/game/tournaments/fcwc/2025/team-analyses/set-plays-defending-corner-strategies.php). Coordinates for both teams use the attacking team's viewpoint so players occupy one shared pitch. Defender-local coordinates would be (100−x, 100−y). Mirror y for a right corner.

```csv
team,player,role,x,y,measured_PL_average,status
Attacking,GK,Rest defence goalkeeper,16,50,NOT FOUND,ESTIMATE
Attacking,LB,Corner taker,99.5,0.5,NOT FOUND,ESTIMATE
Attacking,LCB,Rest defence left,63,36,NOT FOUND,ESTIMATE
Attacking,RCB,Far-post aerial target,94,62,NOT FOUND,ESTIMATE
Attacking,RB,Rest defence right,63,64,NOT FOUND,ESTIMATE
Attacking,LM,Short-corner option,91,12,NOT FOUND,ESTIMATE
Attacking,LCM,Edge of box recycler,81,46,NOT FOUND,ESTIMATE
Attacking,RCM,Near-post runner,92,37,NOT FOUND,ESTIMATE
Attacking,RM,Late arrival,87,65,NOT FOUND,ESTIMATE
Attacking,LS,Central target,91,47,NOT FOUND,ESTIMATE
Attacking,RS,Central far target,90,57,NOT FOUND,ESTIMATE
Defending,GK,Central goal protection,98,50,NOT FOUND,ESTIMATE
Defending,LB,Far-post zone,97,57,NOT FOUND,ESTIMATE
Defending,LCB,Central marking,92,49,NOT FOUND,ESTIMATE
Defending,RCB,Central marking,91,58,NOT FOUND,ESTIMATE
Defending,RB,Near-post zone,97,43,NOT FOUND,ESTIMATE
Defending,LM,Far-side marker,94,66,NOT FOUND,ESTIMATE
Defending,LCM,Mid-box marker,90,39,NOT FOUND,ESTIMATE
Defending,RCM,Edge of box cover,84,44,NOT FOUND,ESTIMATE
Defending,RM,Short option marker,94,17,NOT FOUND,ESTIMATE
Defending,LS,Edge of box cover,84,62,NOT FOUND,ESTIMATE
Defending,RS,Counter-attack outlet,72,50,NOT FOUND,ESTIMATE
```

## 9. Movement and ball speed

Player running bands are from [Bradley et al., Premier League tracking study](https://pubmed.ncbi.nlm.nih.gov/19153866/). Ball speeds calculated from 38 Premier League 2015/16 matches in [StatsBomb Open Data](https://github.com/statsbomb/open-data) using distance divided by event duration; these are horizontal average transit speeds, not peak launch velocity. Retention is from [Carling's Ligue 1 study](https://pubmed.ncbi.nlm.nih.gov/20077273/), since a directly comparable PL figure wasn't found.

```csv
metric,value,unit,status,league,season,sample,source
Jogging,2.00-3.97,m/s,Published speed band,Premier League,2005/06,28 matches,Bradley et al
Running,4.00-5.47,m/s,Published speed band,Premier League,2005/06,28 matches,Bradley et al
High speed running,5.50-6.97,m/s,Published speed band,Premier League,2005/06,28 matches,Bradley et al
Sprinting,above 6.97,m/s,Published speed band,Premier League,2005/06,28 matches,Bradley et al
Short pass under 10m,8.73,m/s,ESTIMATE from event data,Premier League,2015/16,5251 completed passes,StatsBomb
Medium pass 10-30m,12.86,m/s,ESTIMATE from event data,Premier League,2015/16,15140 completed passes,StatsBomb
Long pass over 30m,16.06,m/s,ESTIMATE from event data,Premier League,2015/16,2462 completed passes,StatsBomb
Shot,19.35,m/s,ESTIMATE from event data,Premier League,2015/16,947 shots,StatsBomb
Completed passes before a shot,5.19,passes,ESTIMATE from event data,Premier League,2015/16,1001 shots,StatsBomb
Individual ball retention,NOT FOUND,seconds,NOT FOUND,Premier League,NOT FOUND,NOT FOUND,NOT FOUND
Individual ball retention,1.1,seconds,Measured,Ligue 1,2007-09,28 players in 30 matches,Carling
```

## 10. Differences between levels

All counting statistics are per team per match. FotMob pass accuracy/attempted passes and long-ball attempts are ESTIMATE (arithmetic from published rounded team figures, not guessed); tackles are calculated from recorded totals. The English pyramid is ordered lowest to highest, with NI shown separately, not treated as an English tier.

Goals, shots, fouls, corners and cards: table 1 averages; home advantage: home win percentage minus away win percentage; weaker-team win rate: top vs bottom quartile matches in table 6. Pass accuracy, attempted passes, long-ball attempts and tackles are 2025/26 [FotMob team statistics](https://www.fotmob.com/en-GB/leagues/47/stats/season/27110/teams/accurate_pass_team/premier-league) averaged across clubs, using rounded published passing counts and accuracy to derive attempts.

```csv
league,goals,shots,shots_on_target,pass_accuracy_pct,passes_attempted,long_ball_attempts,tackles,fouls,yellow_cards,red_cards,corners,home_advantage_pp,weaker_team_wins_pct,source
National League,1.409,11.98,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,11.01,1.799,0.082,5.06,11.57,20.00,FD/FF/FB
League Two,1.286,11.927,3.983,68.72,347.5,76.92,15.46,11.313,1.832,0.075,4.912,11.67,20.27,FD/FotMob
League One,1.306,11.930,4.006,73.41,372.6,68.90,15.67,11.224,1.837,0.068,5.045,13.04,18.47,FD/FotMob
Championship,1.268,12.025,3.976,78.08,401.0,59.16,15.18,10.887,1.880,0.056,5.095,13.15,24.55,FD/FotMob
Premier League,1.463,12.935,4.497,82.49,437.0,49.69,16.67,10.754,1.896,0.058,5.166,12.21,8.70,FD/FotMob
Northern Irish Premiership,1.463,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,NOT FOUND,11.78,NOT FOUND,NOT FOUND,4.72,10.53,13.64,NI/FB
```

FotMob source links (2025/26): [Championship passing](https://www.fotmob.com/en-GB/leagues/48/stats/season/27195/teams/accurate_pass_team/championship), [League One passing](https://www.fotmob.com/en-GB/leagues/108/stats/season/27196/teams/accurate_pass_team/league-one), [League Two passing](https://www.fotmob.com/en-GB/leagues/109/stats/season/27197/teams/accurate_pass_team/league-two), [PL long balls](https://www.fotmob.com/en-GB/leagues/47/stats/season/27110/teams/accurate_long_balls_team/premier-league), [Championship long balls](https://www.fotmob.com/en-GB/leagues/48/stats/season/27195/teams/accurate_long_balls_team/championship), [League One long balls](https://www.fotmob.com/en-GB/leagues/108/stats/season/27196/teams/accurate_long_balls_team/league-one), [League Two long balls](https://www.fotmob.com/en-GB/leagues/109/stats/season/27197/teams/accurate_long_balls_team/league-two), [PL tackles](https://www.fotmob.com/en-GB/leagues/47/stats/season/27110/teams/total_tackle_team/premier-league), [Championship tackles](https://www.fotmob.com/en-GB/leagues/48/stats/season/27195/teams/total_tackle_team/championship), [League One tackles](https://www.fotmob.com/en-GB/leagues/108/stats/season/27196/teams/total_tackle_team/league-one), [League Two tackles](https://www.fotmob.com/en-GB/leagues/109/stats/season/27197/teams/total_tackle_team/league-two).

## Ten things that make simulated football look natural

1. Make players move as coordinated units, with the defensive and midfield lines shifting together to follow the ball.
2. Every touch, pass, tackle, save and goal must be visibly consistent with the ball's position and the commentary.
3. Give players realistic acceleration, deceleration and turning, rather than instant direction changes or skating.
4. Make the ball obey realistic momentum, bounce and travel time instead of jumping from player to player.
5. Off-ball players should offer passing angles, make runs, track opponents and cover spaces without everyone chasing the ball.
6. Teams should change shape immediately after turnovers, with attackers countering and defenders retreating or pressing.
7. Let buildup include safe passes, recycling, sideways movement, imperfect touches and occasional long balls, not constant attacks.
8. Animate shots, blocks, headers, goalkeeper dives and tackles with genuine contact and believable follow-through.
9. Vary the tempo and risk according to score, match time, team strength, fitness and tactical approach.
10. Keep the TV camera anticipating play smoothly and show authentic stoppages, restarts, reactions and celebrations without hiding important actions.


## Machine-readable copies

- [01-team-match-averages.csv](football-calibration/01-team-match-averages.csv)
- [02-results-scorelines.csv](football-calibration/02-results-scorelines.csv)
- [03-goal-timing.csv](football-calibration/03-goal-timing.csv)
- [04-goal-types.csv](football-calibration/04-goal-types.csv)
- [05-chances.csv](football-calibration/05-chances.csv)
- [06-strength-gap.csv](football-calibration/06-strength-gap.csv)
- [07-formation-presets.csv](football-calibration/07-formation-presets.csv)
- [08-corner-preset.csv](football-calibration/08-corner-preset.csv)
- [09-movement.csv](football-calibration/09-movement.csv)
- [10-league-comparison.csv](football-calibration/10-league-comparison.csv)

import pandas as pd
import matplotlib.pyplot as plt
old=pd.read_csv('audit_v049z.csv');old['configuration']='25/15 (49z)'; new=pd.read_csv('audit_v050.csv');d=pd.concat([old,new]);d['privation']=d[['death_hunger','death_thirst','death_mixed']].sum(axis=1);d=d[d.day%10==0];g=d.groupby(['configuration','day']).mean(numeric_only=True)
# One interactive HTML chart, each series individually toggleable, no external dependencies.
import json
series=[]
for cfg,frame in g.groupby(level=0):
 for k in ['employed','unemployed','created_jobs','privation','expedition_deaths','public_end','food_stock','potable_water_stock']:
  series.append(dict(name=cfg+' | '+k,x=frame.index.get_level_values(1).tolist(),y=frame[k].tolist(),axis=1 if k in ['public_end','food_stock','potable_water_stock'] else 0))
import plotly.graph_objects as go
f=go.Figure()
for s in series:f.add_scatter(x=s['x'],y=s['y'],name=s['name'],yaxis='y2' if s['axis'] else 'y',visible=True if s['name'].endswith(('employed','privation')) else 'legendonly')
f.update_layout(title='SOUPIR — moyenne de 3 graines, J0–J180',xaxis_title='Jour',yaxis_title='Personnes / postes',yaxis2=dict(title='Jetons / stocks',overlaying='y',side='right'),legend=dict(itemclick='toggle',itemdoubleclick='toggleothers'))
f.write_html('graphique_v050.html',include_plotlyjs=True)

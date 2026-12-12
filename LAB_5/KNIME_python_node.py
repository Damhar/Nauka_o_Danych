# Węzeł Python Script: 2 wejścia tabelaryczne (train/test), 1 wyjście.
import knime.scripting.io as knio
import pandas as pd
from sklearn.linear_model import LinearRegression,Ridge,Lasso
from sklearn.neural_network import MLPRegressor
from sklearn.metrics import r2_score,mean_squared_error,mean_absolute_error
tr=knio.input_tables[0].to_pandas(); te=knio.input_tables[1].to_pandas()
x=tr.drop(columns='target'); z=te.drop(columns='target'); y=tr.target
rows=[]
for name,m in [('Linear',LinearRegression()),('Ridge',Ridge(alpha=1)),('Lasso',Lasso(alpha=.1,max_iter=10000)),('MLP',MLPRegressor(hidden_layer_sizes=(64,32),random_state=42,max_iter=500,batch_size=32))]:
    m.fit(x,y); pred=m.predict(z)
    rows.append([name,r2_score(te.target,pred),mean_squared_error(te.target,pred),mean_absolute_error(te.target,pred)])
knio.output_tables[0]=knio.Table.from_pandas(pd.DataFrame(rows,columns=['model','R2','MSE','MAE']))

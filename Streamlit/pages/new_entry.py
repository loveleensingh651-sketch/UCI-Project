import streamlit as st
import pandas as pd
import pymysql 
conn = pymysql.connect(
    host="localhost",
    user="root",
    password="root",
    database="uci_retail"
)

st.markdown("## New Transaction")
st.caption("This is to add new transaction details to the sql database")

df = pd.read_sql("SELECT * FROM transactions", conn)

st.markdown("#### Last 5 Transactions 📊")
st.dataframe(df.tail())


st.audio_input("Enter")
# cursor = conn.cursor()
# cursor.execute("select * from transactions")
# df=cursor.fetchall()

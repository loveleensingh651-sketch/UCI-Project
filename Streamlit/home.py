import streamlit as st 

new_entry = st.Page("pages/new_entry.py",title = "New Transaction")
analysis = st.Page("pages/analysis.py", title = "Analysis")

pg = st.navigation([new_entry,analysis])
pg.run()
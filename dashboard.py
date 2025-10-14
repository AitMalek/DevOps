import streamlit as st
import psutil
import time
import pandas as pd

st.title("Real-Time System Monitor")

data = []

placeholder = st.empty()

for _ in range(100):
    cpu = psutil.cpu_percent()
    memory = psutil.virtual_memory().percent
    disk = psutil.disk_usage('/').percent
    data.append({"CPU": cpu, "RAM": memory, "DISK": disk, "Time": time.strftime("%H:%M:%S")})
    
    df = pd.DataFrame(data)
    
    with placeholder.container():
        st.line_chart(df.set_index("Time")[["CPU", "RAM", "DISK"]])
        st.metric("CPU", f"{cpu}%")
        st.metric("RAM", f"{memory}%")
        st.metric("DISK", f"{disk}%")
    time.sleep(2)

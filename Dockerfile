# 主程式和隔離抓取服務共用同一個映像檔
# - docker compose：兩個容器，啟動指令不同（見 docker-compose.yml）
# - Hugging Face Spaces 等單一容器平台：start.sh 會在同一個容器裡一起啟動兩個服務
FROM python:3.12-slim
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
# 建置時就產生範例資料並訓練分類器，容器啟動後馬上能用
RUN python data/seed/make_seed.py && python -m ml.train

# Hugging Face Spaces 用 UID 1000 執行容器；讓它能寫 logs/ 等資料夾
RUN useradd --create-home --uid 1000 app && chown -R app /app && chmod +x start.sh
USER app

EXPOSE 8000
# Railway 等平台會用 PORT 環境變數指定連接埠，沒有的話用 8000
CMD ["./start.sh"]

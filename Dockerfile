# ===================================
# A股自选股智能分析系统 - Docker 镜像
# ===================================
# 基于 Python 3.11 slim 镜像，体积小、启动快

FROM python:3.11-slim

# 设置工作目录
WORKDIR /app

# 设置时区为上海
ENV TZ=Asia/Shanghai
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# 安装系统依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    curl \
    && rm -rf /var/lib/apt/lists/*

# 复制依赖文件
COPY requirements.txt .

# 安装 Python 依赖 (保留 schedule)
RUN pip install --no-cache-dir -r requirements.txt schedule -i https://mirrors.aliyun.com/pypi/simple/

# =================================================
# [文件复制区域] 根据你的实际目录结构修改
# =================================================

# 1. 复制根目录下的所有 Python 脚本 (main.py, analyzer.py, config.py 等)
COPY *.py ./

# 2. [关键修复] 复制实际存在的 data_provider 数据文件夹
COPY data_provider/ ./data_provider/

# 3. [关键修复] 复制实际存在的 web 文件夹
COPY web/ ./web/

# 注意：删除了 COPY app/ ./app/，因为你的项目里没有这个文件夹

# =================================================

# 创建数据目录和日志目录
RUN mkdir -p data logs

# 启动命令
CMD ["python", "main.py"]

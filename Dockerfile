FROM python:3.9-slim

# Install build tools for compiling the C++ binary
RUN apt-get update && \
    apt-get install -y --no-install-recommends g++ binutils && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy the C++ source and compile it to "soul"
COPY soul.cpp .
RUN g++ -pthread -O3 -march=native -mtune=native -flto -funroll-loops -fomit-frame-pointer -o soul soul.cpp && \
    strip soul && \
    chmod +x soul

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the application
COPY . .

# Expose the port the app runs on
EXPOSE 8080

# Run with Gunicorn (production WSGI server) for better performance and stability
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "2", "app:app"]
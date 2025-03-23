FROM node:22.14.0-slim

RUN npm install -g pnpm

WORKDIR /app

COPY package.json ./

RUN pnpm install

COPY . .

EXPOSE 3000

RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*

CMD ["sh", "-c", "pnpm run start & while true; do curl -s http://localhost:3000/ || echo 'Health check failed'; echo ''; sleep 1; done"]


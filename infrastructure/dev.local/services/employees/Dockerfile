# The lab realm names its coordinator role in English. Keep this adapter in base.
FROM node:24-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
# Only add the existing role's English alias to reads; writes still need funcionario.
RUN node -e "const fs=require('fs'); const p='src/auth/roles.decorator.ts'; const s=fs.readFileSync(p,'utf8'); if(!s.includes(\"'coordenador'\")) throw Error('Employees roles changed; review base adapter'); fs.writeFileSync(p,s.replace(\"'coordenador'\",\"'coordenador', 'coordinator'\"));"
RUN npm run build
EXPOSE 8080
CMD ["node", "dist/main.js"]

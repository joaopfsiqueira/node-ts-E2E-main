# =============================================================================
# DOCKERFILE - Microsserviço Node.js/TypeScript
# =============================================================================
# Multi-stage build para otimização de tamanho e segurança
# =============================================================================

# -----------------------------------------------------------------------------
# STAGE 1: Build
# -----------------------------------------------------------------------------
FROM node:20-alpine AS builder

# Definir diretório de trabalho
WORKDIR /app

# Copiar arquivos de dependências primeiro (melhor cache)
COPY package*.json ./

# Instalar todas as dependências (incluindo devDependencies para build)
RUN npm ci

# Copiar código fonte
COPY tsconfig.json ./
COPY src ./src

# Compilar TypeScript para JavaScript
RUN npm run build

# -----------------------------------------------------------------------------
# STAGE 2: Production
# -----------------------------------------------------------------------------
FROM node:20-alpine AS production

# Metadata do container
LABEL maintainer="João Siqueira"
LABEL description="Microsserviço de gerenciamento de usuários"
LABEL version="1.0.0"

# Criar usuário não-root para segurança
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodeuser -u 1001 -G nodejs

# Definir diretório de trabalho
WORKDIR /app

# Copiar apenas arquivos de dependências
COPY package*.json ./

# Instalar apenas dependências de produção
RUN npm ci --only=production && \
    npm cache clean --force

# Copiar arquivos compilados do stage de build
COPY --from=builder /app/dist ./dist

# Alterar ownership dos arquivos para o usuário não-root
RUN chown -R nodeuser:nodejs /app

# Usar usuário não-root
USER nodeuser

# Variáveis de ambiente
ENV NODE_ENV=production
ENV PORT=3000

# Expor porta da aplicação
EXPOSE 3000

# Healthcheck para verificar se a aplicação está respondendo
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:3000/ping || exit 1

# Comando para iniciar a aplicação
CMD ["node", "dist/server.js"]

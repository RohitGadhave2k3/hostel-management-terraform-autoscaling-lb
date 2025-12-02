
FROM node:22-alpine

WORKDIR /app

# Copy package files first for better caching
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy the rest of the app
COPY . .

# Ensure vite binary exists and is executable
RUN ls -l node_modules/.bin || true
RUN chmod +x node_modules/.bin/vite || true

EXPOSE 5173
ENV HOST=0.0.0.0
ENV PORT=5173

CMD ["npm", "run", "dev", "--", "--host"]


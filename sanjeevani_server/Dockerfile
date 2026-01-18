FROM node:18-alpine

# Create app directory
WORKDIR /app

# Install app dependencies (use package-lock)
COPY package*.json ./
RUN npm ci --only=production

# Copy app source
COPY . .

# Expose port
EXPOSE 3000

# Default command: start the structured backend
CMD ["npm", "run", "start:backend"]

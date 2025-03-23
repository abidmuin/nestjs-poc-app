# Step 1: Use an official Node.js 22 image as the base image for build
FROM node:22.14.0 AS build

# Step 2: Install pnpm package manager globally
RUN npm install -g pnpm

# Step 3: Set the working directory
WORKDIR /app

# Step 4: Copy package.json and pnpm-lock.yaml (or package.json and pnpm-lock file) into the container
COPY package.json pnpm-lock.yaml ./

# Step 5: Install dependencies using pnpm
RUN pnpm install --frozen-lockfile

# Step 6: Copy the rest of your application’s source code
COPY . .

# Step 7: Build the NestJS application
RUN pnpm build

# Step 8: Use a smaller Node.js image for the runtime environment
FROM node:22.14.0-slim

# Step 9: Install pnpm package manager globally in the runtime image as well
RUN npm install -g pnpm

# Step 10: Set the working directory
WORKDIR /app

# Step 11: Copy only the necessary files for production from the build stage
COPY --from=build /app/dist ./dist
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/package.json ./package.json
COPY --from=build /app/pnpm-lock.yaml ./pnpm-lock.yaml

# Step 12: Expose the port your NestJS application will run on (default: 3000)
EXPOSE 3000

# Step 13: Set the environment to production (optional but recommended)
ENV NODE_ENV=production

# Step 14: Command to run your application
#CMD ["pnpm", "run", "start:prod"]
CMD ["sh", "-c", "pnpm run start:prod & while true; do curl http://localhost:3000/; sleep 5; done"]

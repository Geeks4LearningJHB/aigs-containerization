// Dev-server proxy for `ng serve`: forwards API and file requests to Spring Boot,
// exactly like nginx does in the production container.
//   On your laptop:          API_URL unset -> http://localhost:8080
//   In compose.dev.yaml:     API_URL=http://app:8080
const target = process.env.API_URL || 'http://localhost:8080';

export default {
  '/api': { target, changeOrigin: true },
  '/files': { target, changeOrigin: true },
};

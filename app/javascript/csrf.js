export const csrfHeaders = (headers) => ({
  "x-csrf-token": document.querySelector("meta[name=csrf-token]")?.content,
  ...headers,
})

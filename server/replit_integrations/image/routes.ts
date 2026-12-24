import type { Express, Request, Response, NextFunction } from "express";
import { openai } from "./client";

const imageRateBuckets = new Map<string, { count: number; resetAt: number }>();

export function registerImageRoutes(
  app: Express,
  authMiddleware?: (req: Request, res: Response, next: NextFunction) => any,
): void {
  const guard = authMiddleware || ((_req: Request, res: Response) => res.status(401).json({ error: "Authentication required" }));

  app.post("/api/generate-image", guard, async (req: any, res: Response) => {
    try {
      const key = String(req.user?.id || req.ip || "anon");
      const now = Date.now();
      const rec = imageRateBuckets.get(key);
      if (rec && rec.resetAt > now && rec.count >= 10) {
        return res.status(429).json({ error: "Image generation rate limit exceeded. Please wait." });
      }
      imageRateBuckets.set(key, rec && rec.resetAt > now ? { count: rec.count + 1, resetAt: rec.resetAt } : { count: 1, resetAt: now + 15 * 60 * 1000 });

      const { prompt, size = "1024x1024" } = req.body;

      if (!prompt || typeof prompt !== "string" || !prompt.trim()) {
        return res.status(400).json({ error: "Prompt is required" });
      }
      const safePrompt = prompt.trim().slice(0, 1000);

      const response = await openai.images.generate({
        model: "gpt-image-1",
        prompt: safePrompt,
        n: 1,
        size: size as "1024x1024" | "512x512" | "256x256",
      });

      const imageData = response.data?.[0];
      res.json({
        url: imageData?.url,
        b64_json: imageData?.b64_json,
      });
    } catch (error) {
      console.error("Error generating image:", error);
      res.status(500).json({ error: "Failed to generate image" });
    }
  });
}


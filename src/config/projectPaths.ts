import fs from 'fs';
import path from 'path';

export const projectRoot = process.cwd();
export const artifactRoot = path.join(projectRoot, 'report');
export const cucumberReportDir = path.join(artifactRoot, 'cucumber');
export const playwrightReportDir = path.join(artifactRoot, 'playwright');
export const traceDir = path.join(artifactRoot, 'traces');
export const screenshotDir = path.join(artifactRoot, 'screenshots');
export const videoDir = path.join(artifactRoot, 'videos');

export function ensureArtifactDirectories(): void {
  [artifactRoot, cucumberReportDir, playwrightReportDir, traceDir, screenshotDir, videoDir].forEach((directory) => {
    fs.mkdirSync(directory, { recursive: true });
  });
}

export function createTracePath(prefix = 'trace'): string {
  return path.join(traceDir, `${prefix}-${Date.now()}.zip`);
}

export function createScreenshotPath(prefix = 'failure'): string {
  return path.join(screenshotDir, `${prefix}-${Date.now()}.png`);
}

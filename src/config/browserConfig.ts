import { videoDir } from './projectPaths';
import { executionConfig } from './executionConfig';

export const browserLaunchOptions = {
  headless: executionConfig.headless,
  slowMo: executionConfig.slowMo,
  args: ['--start-maximized'],
};

export const browserContextOptions = {
  viewport: null,
  recordVideo: executionConfig.videoMode === 'off'
    ? undefined
    : {
        dir: videoDir,
        size: { width: 1920, height: 1080 },
      },
};

export const tracingOptions = {
  screenshots: true,
  snapshots: true,
  sources: true,
};

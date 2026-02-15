export type LevelConfig = {
    StageIncrement: number,
    PlatformSize: Vector3,
    ObstacleSpacing: number,
    TotalLevels: number,
}

local Constants = {
    STAGE_INCREMENT = 20,
    PLATFORM_SIZE = Vector3.new(16, 1, 16),
    OBSTACLE_SPACING = 28,
    TOTAL_LEVELS = 5000,
    COLORS = {
        Color3.fromRGB(255, 89, 89), -- Red
        Color3.fromRGB(255, 170, 0), -- Orange
        Color3.fromRGB(255, 255, 0), -- Yellow
        Color3.fromRGB(75, 255, 75), -- Green
        Color3.fromRGB(0, 255, 255), -- Cyan
        Color3.fromRGB(85, 170, 255), -- Blue
        Color3.fromRGB(170, 85, 255), -- Purple
    }
}

return Constants

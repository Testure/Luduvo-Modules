const Spring = {}
Spring.__index = Spring

const EMOD = 2.718281828

type SpringInternal = {
    Position: vector | number,
    StartTime: number,
    Velocity: vector | number,
    Acceleration: vector | number,
    Damper: number,
    Step: number
}

export type Spring = typeof(setmetatable({} :: SpringInternal, Spring))

function Spring.new(position: vector | number, velocity: vector | number, damper: number, step: number): Spring
    local self: Spring = setmetatable({}, Spring)
    self.Position = position
    self.Velocity = velocity
    self.Acceleration = if typeof(position) == "number" then 0 else if typeof(position) == "Vector3" then Vector3.zero else Vector2.new()
    self.Damper = damper
    self.Step = step
    self.StartTime = os.clock()
    return self
end

function Spring.Solve(self: Spring, now: number, target: vector | number, noUpdate: boolean)
    local Position = self.Position
    local StartTime = self.StartTime
    local Velocity = self.Velocity
    local Damper = self.Damper
    local Step = self.Step

    local DeltaTime = (now - StartTime)

    local NewPos, NewVel, NewAccel
    if Damper == 1 then
        local PosDiffInverse = Position - target
        local CMod = Velocity/Step + PosDiffInverse
        local EMod = 2.718281828^(Step*DeltaTime)
        NewPos = target + (PosDiffInverse + CMod*Step*DeltaTime)/EMod
        NewVel = Step*(CMod - PosDiffInverse - CMod*Step*DeltaTime)/EMod
        NewAccel = Step*Step*(PosDiffInverse-2*CMod+CMod*Step*DeltaTime)/EMod
    elseif Damper < 1 then
        local CirCurve = (1 - Damper*Damper)^0.5
        local PosDiffInverse = Position - target
        local CMod = (Velocity/Step + Damper*PosDiffInverse)/CirCurve
        local CosCurve = math.cos(CirCurve*Step*DeltaTime)
        local SinCurve = math.sin(CirCurve*Step*DeltaTime)
        local EMod = 2.718281828^(Damper*Step*DeltaTime)
        NewPos = target + (PosDiffInverse*CosCurve + CMod*SinCurve)/EMod
        NewVel = Step * ((CirCurve*CMod - Damper*PosDiffInverse) * CosCurve-(CosCurve*PosDiffInverse+Damper*CMod)*SinCurve)/EMod
        NewAccel = Step*Step*((Damper*Damper*PosDiffInverse-2*CirCurve*Damper*CMod-CirCurve*CirCurve*PosDiffInverse)
            *CirCurve+(Damper*Damper*CMod+2*CirCurve*Damper*PosDiffInverse-CirCurve*CirCurve*CMod)*SinCurve)/EMod
    else
        Damper = 1
    end

    if not noUpdate then
        self.Position = NewPos
        self.Velocity = NewVel
        self.Acceleration = NewAccel
        self.StartTime = now
    end
end

return Spring
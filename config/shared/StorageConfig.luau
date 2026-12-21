--!strict
-- Memory works offline. For a private Studio test use Development.
-- Production also requires an explicitly approved nonzero universe ID.
return table.freeze({
	mode = "Development",
	productionUniverse = 0,
	developmentUniverse = 10788700143, -- only needed for a published non-Studio test server
	autosaveSeconds = 60,
	leaseSeconds = 180,
})

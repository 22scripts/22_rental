Config = {}

-- Framework : 'esx' | 'qb' | 'qbox'
Config.Framework = 'esx'
-- ESXMode : 'old' | 'new'  (ignoré si Framework != 'esx')
Config.ESXMode   = 'new'


Config.RentalPed = {
    coords = vector4(-631.61, 6972.39, 24.52, 273.73),
    model  = 'a_m_m_farmer_01',
    blip   = { sprite = 225, display = 4, scale = 0.6, colour = 25, name = 'Location de Véhicules' }
}

Config.DeletePed = {
    coords = vector4(-3293.96, 6195.72, 13.78, 100.96),
    model  = 's_m_m_dockwork_01'
}

Config.ReturnPed2 = {
    coords = vector4(34.92, 6451.09, 31.43, 227.33),
    model  = 's_m_m_dockwork_01'
}

Config.ReturnPoints = {
    {
        coords = vector3(-3300.05, 6199.22, 13.65),
        blip   = { sprite = 225, display = 4, scale = 0.6, colour = 1, name = 'Location - Retour Véhicule' }
    },
    {
        coords = vector3(32.68, 6446.33, 31.43),
        blip   = { sprite = 225, display = 4, scale = 0.6, colour = 1, name = 'Location - Retour Véhicule' }
    }
}

Config.Vehicles = {
    { model = 'faggio',   label = 'Faggio',   price = 300, image = 'faggio.webp'   },
    { model = 'kalahari', label = 'Kalahari', price = 500, image = 'kalahari.webp' }
}

Config.DeletePrice       = 100
Config.GovernmentAccount = 'society_gouv'  -- ESX : compte esx_addonaccount

Config.SpawnLocations = {
    { x = -639.03, y = 6990.40, z = 24.32, h = 181.04 },
    { x = -634.98, y = 6990.60, z = 24.32, h = 180.26 },
    { x = -630.16, y = 6990.60, z = 24.32, h = 177.90 },
    { x = -621.43, y = 6991.51, z = 24.32, h = 175.81 },
    { x = -625.68, y = 6991.90, z = 24.32, h = 173.37 },
    { x = -627.57, y = 6977.78, z = 24.32, h = 267.34 },
    { x = -628.46, y = 6969.02, z = 24.32, h = 267.34 },
    { x = -639.27, y = 6987.02, z = 24.32, h = 257.32 },
}
Config.SpawnRadius = 5.0

Config.PlatePrefix = 'LOC'
Config.PlateMin    = 1000
Config.PlateMax    = 9999

Config.DiscordWebhook = {
    enabled = false,
    url     = '',
    colors  = { rented = 3066993, returned = 15105570, deleted = 15158332 },
    footer  = '22_rental'
}

Config.InteractionDistance = 3.0
Config.DrawDistance        = 20.0

Config.Markers = {
    enabled      = true,
    type         = 1,
    size         = { x = 3.0, y = 3.0, z = 1.0 },
    color        = { r = 255, g = 0, b = 0, a = 100 },
    bobUpAndDown = false,
    faceCamera   = false,
    rotate       = false
}

Config.Notifications = {
    alreadyRented     = "Vous avez déjà un véhicule loué. Vous pouvez le supprimer au point indiqué sur votre GPS.",
    notEnoughMoney    = "Vous n'avez pas assez d'argent.",
    noVehicleToDelete = "Vous n'avez pas de véhicule à supprimer.",
    vehicleRented     = "Vous avez loué un %s pour $%s.",
    vehicleReady      = "Votre %s est prêt. Plaque: %s",
    vehicleReturned   = "Vous avez rendu le véhicule.",
    vehicleDeleted    = "Vous avez payé %s$ pour supprimer le véhicule.",
    refundReceived    = "Vous avez été remboursé de $%s",
    notRentedVehicle  = "Ce n'est pas le véhicule loué.",
    noVehicleToReturn = "Vous n'avez pas de véhicule loué à rendre.",
    vehicleRecovered  = "Votre véhicule de location a été récupéré.",
    noSpawnAvailable  = "Aucun emplacement de spawn disponible."
}

Config.HelpNotifications = {
    openRental    = "Appuyez sur ~INPUT_CONTEXT~ pour voir les locations",
    deleteVehicle = "Appuyez sur ~INPUT_CONTEXT~ pour supprimer le véhicule pour %s$",
    returnVehicle = "Appuyez sur ~INPUT_CONTEXT~ pour rendre le véhicule"
}

SELECT 
    BSOrganizacion.OrganizacionID,
    BSOrganizacion.Nombre,
    BSOrganizacion.RazonSocial,
    BSOrganizacion.CUIT,
    BSOrganizacion.Email,
    BSCategoriaFiscal.Nombre as CategoriaFiscal,
    BSDireccion.Calle,
    BSDireccion.Numero,
    BSDireccion.Piso,
    BSDireccion.Dpto,
    BSDireccion.CodigoPostal,
    BSLocalidad.Nombre as Localidad,
    BSProvincia.Nombre as Provincia,
    BSPais.Nombre as Pais,
    BSTelefono.Numero as Telefono
FROM BSOrganizacion
LEFT JOIN BSCategoriaFiscal ON BSOrganizacion.CategoriaFiscalID = BSCategoriaFiscal.CategoriaFiscalID
LEFT JOIN BSDireccion ON BSOrganizacion.OrganizacionID = BSDireccion.OrganizacionID
LEFT JOIN BSLocalidad ON BSDireccion.LocalidadID = BSLocalidad.LocalidadID
LEFT JOIN BSProvincia ON BSDireccion.ProvinciaID = BSProvincia.ProvinciaID
LEFT JOIN BSPais ON BSDireccion.PaisID = BSPais.PaisID
LEFT JOIN BSTelefono ON BSOrganizacion.OrganizacionID = BSTelefono.OrganizacionID
WHERE BSOrganizacion.EsProveedor = 1
AND BSOrganizacion.Activo = 1
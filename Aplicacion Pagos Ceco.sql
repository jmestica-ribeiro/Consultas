
SELECT
Factura.TransaccionID AS FacturaID,
Factura.NumeroDocumento AS FacturaComprobante,
Factura.Nombre AS FacturaNombre,
Factura.Descripcion AS FacturaDescripcion,
Factura.Fecha AS FacturaFecha,
Factura.ImporteTotal AS FacturaImporte,
tsFactura.Nombre AS FacturaTipo,
cpFactura.Nombre AS FacturaCondicionPago,

-- Centro de Costos de la Factura
ccFactura.Nombre AS FacturaCentroCostos,

Pago.TransaccionID AS PagoID,
Pago.NumeroDocumento AS PagoComprobante,
Pago.Nombre AS PagoNombre,
Pago.Fecha AS PagoFecha,
Pago.ImporteTotal AS PagoImporte,
tsPago.Nombre AS PagoTipo,
otPago.TotalRetencionesMonPrincipal AS PagoTotalRetencionesMonPpal,
otPago.TotalCtaCteMonPrincipal AS PagoTotalCtaCteMonPpal,

BSAsientoItemCancelacion.ImporteMonTransaccion AS ImporteAplicado,
BSAsientoItemCancelacion.ImporteMonPrincipal AS ImporteAplicadoMonPpal,
BSAsientoItemCancelacion.Fecha AS FechaAplicacion,

o.Nombre AS Organizacion,
o.CUIT AS OrganizacionCUIT,

e.Nombre AS Empresa

FROM BSAsientoItemCancelacion

INNER JOIN BSAsientoItem PagoItem ON BSAsientoItemCancelacion.AsientoItemIDOrigen = PagoItem.AsientoItemID
INNER JOIN BSTransaccion Pago ON PagoItem.TransaccionID = Pago.TransaccionID
INNER JOIN FAFTransaccionSubtipo tsPago ON Pago.TransaccionSubtipoID = tsPago.TransaccionSubtipoID
INNER JOIN FAFTransaccionCategoria tcPago ON tsPago.TransaccionCategoriaID = tcPago.TransaccionCategoriaID

INNER JOIN BSAsientoItem FacturaItem ON BSAsientoItemCancelacion.AsientoItemIDDestino = FacturaItem.AsientoItemID
INNER JOIN BSTransaccion Factura ON FacturaItem.TransaccionID = Factura.TransaccionID
INNER JOIN FAFTransaccionSubtipo tsFactura ON Factura.TransaccionSubtipoID = tsFactura.TransaccionSubtipoID
INNER JOIN FAFTransaccionCategoria tcFactura ON tsFactura.TransaccionCategoriaID = tcFactura.TransaccionCategoriaID

LEFT JOIN BSOperacion opFactura ON Factura.TransaccionID = opFactura.TransaccionID
LEFT JOIN BSOperacionTesoreria otPago ON Pago.TransaccionID = otPago.TransaccionID
LEFT JOIN BSOrganizacion o ON COALESCE(opFactura.OrganizacionID, otPago.OrganizacionID) = o.OrganizacionID

LEFT JOIN BSCondicionPago cpFactura ON opFactura.CondicionPagoID = cpFactura.CondicionPagoID

-- JOIN para obtener el Centro de Costos de la Factura
LEFT JOIN BSTransaccionDimension tdFactura ON Factura.TransaccionID = tdFactura.TransaccionID 
    AND tdFactura.DimensionID = 999999
LEFT JOIN BSCentroCosto ccFactura ON tdFactura.RegistroID = ccFactura.CentroCostoID

INNER JOIN FAFEmpresa e ON Factura.EmpresaID = e.EmpresaID

WHERE
tcFactura.TransaccionCategoriaID IN (-8, (SELECT TransaccionCategoriaID FROM FAFTransaccionCategoria WHERE Codigo = 'Factura de Compra'))
AND tcPago.TransaccionCategoriaID IN (-31, -44)
AND ISNULL(BSAsientoItemCancelacion.Activo, 0) <> 0
AND BSAsientoItemCancelacion.Fecha >= '2025-12-01'
AND BSAsientoItemCancelacion.Fecha <= '2025-12-31'

ORDER BY
BSAsientoItemCancelacion.Fecha DESC,
Factura.NumeroDocumento,
Pago.NumeroDocumento;

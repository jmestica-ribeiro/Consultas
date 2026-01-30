-- En el modelo de datos de Finnegans, estas relaciones se manejan a través de la tabla BSOperacionItemCancelacion, 
--que permite vincular diferentes tipos de documentos:

-- Factura de Compra ↔ Orden de Compra: Una factura de compra puede vincularse directamente a una orden de compra a 
-- través de BSOperacionItemCancelacion.

-- Factura de Compra ↔ Recepción: Una factura de compra también puede vincularse a una recepción
-- (que a su vez puede estar vinculada a una orden de compra)

SELECT 
    -- Datos de la Factura
    Factura.TransaccionID AS FacturaID,
    Factura.Nombre AS FacturaNombre,
    Factura.NumeroDocumento AS FacturaComprobante,
    Factura.Fecha AS FacturaFecha,
    SubtipoFactura.Nombre AS FacturaTipo,
    
    -- Datos de la Orden de Compra (si existe)
    OrdenCompra.TransaccionID AS OrdenCompraID,
    OrdenCompra.Nombre AS OrdenCompraNombre,
    OrdenCompra.NumeroDocumento AS OrdenCompraComprobante,
    OrdenCompra.Fecha AS OrdenCompraFecha,
    SubtipoOC.Nombre AS OrdenCompraTipo,
    
    -- Información de vinculación
    CASE 
        WHEN OrdenCompra.TransaccionID IS NOT NULL THEN 'Con Orden de Compra - Recepción'
        ELSE 'Sin Orden de Compra'
    END AS TieneOrigenOC,
    
    -- Datos del proveedor
    Proveedor.Nombre AS ProveedorNombre,
    
    -- Datos del producto vinculado
    Producto.Nombre AS ProductoNombre,
    ItemFactura.CantidadWorkflow AS CantidadFacturada,
    ItemFactura.Precio AS PrecioFactura,
    ItemFactura.Importe AS ImporteFactura

FROM BSTransaccion Factura
    INNER JOIN FAFTransaccionSubtipo SubtipoFactura ON Factura.TransaccionSubtipoID = SubtipoFactura.TransaccionSubtipoID
    INNER JOIN FAFTransaccionCategoria CategoriaFactura ON SubtipoFactura.TransaccionCategoriaID = CategoriaFactura.TransaccionCategoriaID
    INNER JOIN BSOperacion OpFactura ON Factura.TransaccionID = OpFactura.TransaccionID
    INNER JOIN BSOrganizacion Proveedor ON OpFactura.OrganizacionID = Proveedor.OrganizacionID
    INNER JOIN BSOperacionItem ItemFactura ON Factura.TransaccionID = ItemFactura.TransaccionID
    INNER JOIN BSProducto Producto ON ItemFactura.ProductoID = Producto.ProductoID
    
    -- LEFT JOIN para permitir facturas sin orden de compra previa
    LEFT JOIN BSOperacionItemCancelacion Vinculacion ON ItemFactura.OperacionItemID = Vinculacion.OperacionItemIDDestino
        AND Vinculacion.Activo = 1
    LEFT JOIN BSOperacionItem ItemOC ON Vinculacion.OperacionItemIDOrigen = ItemOC.OperacionItemID
    LEFT JOIN BSTransaccion OrdenCompra ON ItemOC.TransaccionID = OrdenCompra.TransaccionID
    LEFT JOIN FAFTransaccionSubtipo SubtipoOC ON OrdenCompra.TransaccionSubtipoID = SubtipoOC.TransaccionSubtipoID

WHERE 
    -- Filtrar solo facturas de compra
    CategoriaFactura.Codigo IN ('Factura de Compra', 'Factura de Compra Contado')
    AND ItemFactura.Tipo = 0  -- Solo items de producto
    -- Filtro para diciembre 2025
    AND Factura.Fecha >= '2025-12-01'
    AND Factura.Fecha <= '2025-12-31'
    
ORDER BY 
    Factura.Fecha DESC,
    Factura.TransaccionID
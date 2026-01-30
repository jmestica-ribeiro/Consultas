
SELECT 
    t.TransaccionID,
    t.Fecha,
    t.NumeroInterno AS [Doc-nro interno],
    t.NumeroDocumento AS [Numero Comprobante],
    o.Nombre AS Proveedor,
    t.Descripcion,
    t.ImporteTotal AS Total,

    ISNULL(SUM(CASE 
        WHEN ai.ItemTipo NOT IN (5) 
        AND c.ImpactaCtasCtes = 0
        THEN ai.ImporteMonPrincipal * ai.DebeHaber 
        ELSE 0 
    END), 0) AS [T.valores],
  
    ISNULL(SUM(CASE 
        WHEN c.ImpactaCtasCtes = 1 
        THEN ai.ImporteMonPrincipal * ai.DebeHaber 
        ELSE 0 
    END), 0) AS [T.cta cte],

    ISNULL(SUM(CASE 
        WHEN ai.ItemTipo NOT IN (5)
        AND c.ImpactaCtasCtes = 0 
        AND c.ImpactaResultados = 1 
        THEN ai.ImporteMonPrincipal * ai.DebeHaber 
        ELSE 0 
    END), 0) AS [T.otros],

    ISNULL(SUM(CASE 
        WHEN ai.ItemTipo = 5 
        THEN ai.ImporteMonPrincipal * ai.DebeHaber 
        ELSE 0 
    END), 0) AS [T.reten]

FROM BSTransaccion t
    INNER JOIN FAFTransaccionSubtipo ts ON t.TransaccionSubtipoID = ts.TransaccionSubtipoID
    INNER JOIN FAFTransaccionCategoria tc ON ts.TransaccionCategoriaID = tc.TransaccionCategoriaID
    LEFT JOIN BSOperacionTesoreria ot ON t.TransaccionID = ot.TransaccionID
    LEFT JOIN BSOrganizacion o ON ot.OrganizacionID = o.OrganizacionID
    INNER JOIN FAFEmpresa e ON t.EmpresaID = e.EmpresaID
    LEFT JOIN BSEstado est ON t.EstadoID = est.EstadoID
    LEFT JOIN BSAsientoItem ai ON t.TransaccionID = ai.TransaccionID
    LEFT JOIN BSCuenta c ON ai.CuentaID = c.CuentaID


-- Fecha de prueba
WHERE tc.TransaccionCategoriaID = -31 
    AND t.Fecha >= '2025-12-01'
    AND t.Fecha <= '2025-12-31'

GROUP BY 
    t.TransaccionID, t.Fecha, t.NumeroInterno, t.NumeroDocumento, 
    o.Nombre, t.Descripcion, t.ImporteTotal
ORDER BY t.Fecha DESC, t.NumeroInterno DESC;

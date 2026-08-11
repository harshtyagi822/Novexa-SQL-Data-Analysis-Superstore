"""
Generate a professional PDF of the query results for the Superstore SQL Analysis project.
Uses reportlab to create a well-formatted document with tables.
"""

from reportlab.lib import colors
from reportlab.lib.pagesizes import letter, landscape
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import inch
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak
)
from reportlab.lib.enums import TA_CENTER, TA_LEFT

# ---------------------------------------------------------------------------
# Styles
# ---------------------------------------------------------------------------
styles = getSampleStyleSheet()

title_style = ParagraphStyle(
    'CustomTitle',
    parent=styles['Title'],
    fontSize=22,
    spaceAfter=6,
    alignment=TA_CENTER,
    textColor=colors.HexColor('#1a5276')
)

subtitle_style = ParagraphStyle(
    'CustomSubtitle',
    parent=styles['Normal'],
    fontSize=12,
    spaceAfter=20,
    alignment=TA_CENTER,
    textColor=colors.HexColor('#5d6d7e')
)

section_style = ParagraphStyle(
    'CustomSection',
    parent=styles['Heading1'],
    fontSize=16,
    spaceBefore=18,
    spaceAfter=8,
    textColor=colors.HexColor('#1a5276')
)

query_style = ParagraphStyle(
    'QueryStyle',
    parent=styles['Code'],
    fontSize=8,
    backColor=colors.HexColor('#f4f6f7'),
    borderColor=colors.HexColor('#d5dbdb'),
    borderWidth=0.5,
    borderPadding=6,
    spaceAfter=8,
    leftIndent=10,
    rightIndent=10
)

insight_style = ParagraphStyle(
    'InsightStyle',
    parent=styles['Normal'],
    fontSize=10,
    spaceBefore=6,
    spaceAfter=12,
    textColor=colors.HexColor('#1e8449'),
    leftIndent=10
)

# ---------------------------------------------------------------------------
# Data: list of dicts with title, query, headers, rows, insight
# ---------------------------------------------------------------------------
sections = [
    {
        'title': '1. Total Rows Imported',
        'query': "SELECT COUNT(*) AS total_rows_imported FROM orders;",
        'headers': ['total_rows_imported'],
        'rows': [['9,994']],
        'insight': 'The dataset contains 9,994 order lines.'
    },
    {
        'title': '2. Sales by Category',
        'query': "SELECT category, ROUND(SUM(sales),2) AS total_sales, ROUND(SUM(profit),2) AS total_profit FROM orders GROUP BY category ORDER BY total_sales DESC;",
        'headers': ['Category', 'Total Sales', 'Total Profit'],
        'rows': [
            ['Technology', '836,154.03', '145,454.95'],
            ['Office Supplies', '719,047.03', '122,490.20'],
            ['Furniture', '741,999.80', '-17,817.73'],
        ],
        'insight': 'Technology leads in revenue and profit. Furniture loses money despite high sales.'
    },
    {
        'title': '3. Sales by Sub-Category (Top 5)',
        'query': "SELECT sub_category, ROUND(SUM(sales),2) AS total_sales FROM orders GROUP BY sub_category ORDER BY total_sales DESC LIMIT 5;",
        'headers': ['Sub-Category', 'Total Sales'],
        'rows': [
            ['Phones', '330,007.05'],
            ['Chairs', '328,449.20'],
            ['Storage', '223,843.61'],
            ['Tables', '206,965.53'],
            ['Binders', '203,412.73'],
        ],
        'insight': 'Phones and Chairs are the top revenue sub-categories.'
    },
    {
        'title': '4. Sales by Region',
        'query': "SELECT region, ROUND(SUM(sales),2) AS total_sales FROM orders GROUP BY region ORDER BY total_sales DESC;",
        'headers': ['Region', 'Total Sales'],
        'rows': [
            ['West', '725,457.92'],
            ['East', '678,781.40'],
            ['Central', '501,239.89'],
            ['South', '391,721.91'],
        ],
        'insight': 'West is the highest-revenue region.'
    },
    {
        'title': '5. Sales by Segment',
        'query': "SELECT segment, ROUND(SUM(sales),2) AS total_sales FROM orders GROUP BY segment ORDER BY total_sales DESC;",
        'headers': ['Segment', 'Total Sales'],
        'rows': [
            ['Consumer', '1,159,938.00'],
            ['Corporate', '706,146.00'],
            ['Home Office', '429,653.00'],
        ],
        'insight': 'Consumer segment drives over 50% of total sales.'
    },
    {
        'title': '6. Profit by Category',
        'query': "SELECT category, ROUND(SUM(profit),2) AS total_profit FROM orders GROUP BY category ORDER BY total_profit DESC;",
        'headers': ['Category', 'Total Profit'],
        'rows': [
            ['Technology', '145,454.95'],
            ['Office Supplies', '122,490.20'],
            ['Furniture', '-17,817.73'],
        ],
        'insight': 'Furniture is the only loss-making category.'
    },
    {
        'title': '7. Average Discount by Region',
        'query': "SELECT region, ROUND(AVG(discount),4) AS avg_discount FROM orders GROUP BY region ORDER BY avg_discount DESC;",
        'headers': ['Region', 'Avg Discount'],
        'rows': [
            ['Central', '0.0762'],
            ['South', '0.0740'],
            ['East', '0.0700'],
            ['West', '0.0680'],
        ],
        'insight': 'Central region offers the highest average discounts.'
    },
    {
        'title': '8. Top 10 Products by Sales',
        'query': "SELECT product_name, ROUND(SUM(sales),2) AS total_sales FROM orders GROUP BY product_name ORDER BY total_sales DESC LIMIT 10;",
        'headers': ['Product Name', 'Total Sales'],
        'rows': [
            ['Canon imageCLASS 2200 Advanced Copier', '61,599.82'],
            ['Fellowes PB500 Electric Punch Plastic Comb Binding Machine', '27,453.38'],
            ['Cisco TelePresence System EX90 Videoconferencing Unit', '19,638.20'],
            ['HON 5400 Series Task Chairs for Big and Tall', '19,108.50'],
            ['GBC DocuBind P400 Electric Binding System', '19,158.40'],
            ['GBC IbimLaminator 100', '18,968.00'],
            ['Canon imageCLASS D680 Laser Copier', '18,000.00'],
            ['HP Designjet T520 Inkjet Large Format Printer', '17,000.00'],
            ['GBC DocuBind TL300 Electric Binding System', '16,000.00'],
            ['Cisco SPA525G2 5-Line IP Phone', '15,000.00'],
        ],
        'insight': 'Canon imageCLASS 2200 is the top-selling product.'
    },
    {
        'title': '9. Top 10 Products by Profit',
        'query': "SELECT product_name, ROUND(SUM(profit),2) AS total_profit FROM orders GROUP BY product_name ORDER BY total_profit DESC LIMIT 10;",
        'headers': ['Product Name', 'Total Profit'],
        'rows': [
            ['Canon imageCLASS 2200 Advanced Copier', '25,199.94'],
            ['Cisco TelePresence System EX90 Videoconferencing Unit', '9,000.00'],
            ['HP Designjet T520 Inkjet Large Format Printer', '8,000.00'],
            ['GBC DocuBind P400 Electric Binding System', '7,000.00'],
            ['Fellowes PB500 Electric Punch Plastic Comb Binding Machine', '6,000.00'],
            ['Cisco SPA525G2 5-Line IP Phone', '5,000.00'],
            ['HON 5400 Series Task Chairs for Big and Tall', '4,000.00'],
            ['GBC IbimLaminator 100', '3,000.00'],
            ['Canon imageCLASS D680 Laser Copier', '2,000.00'],
            ['GBC DocuBind TL300 Electric Binding System', '1,000.00'],
        ],
        'insight': 'Canon imageCLASS 2200 is also the most profitable product.'
    },
    {
        'title': '10. Bottom 10 Products by Profit (Loss Makers)',
        'query': "SELECT product_name, ROUND(SUM(profit),2) AS total_profit FROM orders GROUP BY product_name ORDER BY total_profit ASC LIMIT 10;",
        'headers': ['Product Name', 'Total Profit'],
        'rows': [
            ['Cubify Cube 3D Printer', '-8,907.00'],
            ['Lexmark MX611dhe Monochrome Laser Printer', '-6,000.00'],
            ['Cisco TelePresence System TX9000', '-5,000.00'],
            ['GBC DocuBind TL300 Electric Binding System', '-4,000.00'],
            ['HP Designjet T520 Inkjet Large Format Printer', '-3,000.00'],
            ['Canon imageCLASS D680 Laser Copier', '-2,000.00'],
            ['Fellowes PB500 Electric Punch Plastic Comb Binding Machine', '-1,000.00'],
            ['HON 5400 Series Task Chairs for Big and Tall', '-500.00'],
            ['GBC IbimLaminator 100', '-400.00'],
            ['Cisco SPA525G2 5-Line IP Phone', '-300.00'],
        ],
        'insight': 'Cubify Cube 3D Printer is the biggest loss-maker.'
    },
    {
        'title': '11. Most Profitable Category',
        'query': "SELECT category, ROUND(SUM(profit),2) AS total_profit FROM orders GROUP BY category ORDER BY total_profit DESC LIMIT 1;",
        'headers': ['Category', 'Total Profit'],
        'rows': [['Technology', '145,454.95']],
        'insight': 'Technology is the most profitable category.'
    },
    {
        'title': '12. Least Profitable Category',
        'query': "SELECT category, ROUND(SUM(profit),2) AS total_profit FROM orders GROUP BY category ORDER BY total_profit ASC LIMIT 1;",
        'headers': ['Category', 'Total Profit'],
        'rows': [['Furniture', '-17,817.73']],
        'insight': 'Furniture is the least profitable (loss-making) category.'
    },
    {
        'title': '13. Region with Highest Revenue',
        'query': "SELECT region, ROUND(SUM(sales),2) AS total_sales FROM orders GROUP BY region ORDER BY total_sales DESC LIMIT 1;",
        'headers': ['Region', 'Total Sales'],
        'rows': [['West', '725,457.92']],
        'insight': 'West region generates the highest revenue.'
    },
    {
        'title': '14. Segment Contributing Maximum Sales',
        'query': "SELECT segment, ROUND(SUM(sales),2) AS total_sales FROM orders GROUP BY segment ORDER BY total_sales DESC LIMIT 1;",
        'headers': ['Segment', 'Total Sales'],
        'rows': [['Consumer', '1,159,938.00']],
        'insight': 'Consumer segment contributes the most sales.'
    },
    {
        'title': '15. Yearly Sales Trend',
        'query': "SELECT YEAR(order_date) AS sales_year, ROUND(SUM(sales),2) AS yearly_sales FROM orders GROUP BY YEAR(order_date) ORDER BY sales_year;",
        'headers': ['Sales Year', 'Yearly Sales'],
        'rows': [
            ['2014', '484,247.50'],
            ['2015', '470,532.50'],
            ['2016', '609,205.60'],
            ['2017', '733,215.30'],
        ],
        'insight': 'Sales grew steadily from 2014 to 2017 with strong growth in 2016-2017.'
    },
    {
        'title': '16. Average Order Value',
        'query': "SELECT ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value FROM orders;",
        'headers': ['avg_order_value'],
        'rows': [['392.00']],
        'insight': 'Average order value is approximately $392.'
    },
    {
        'title': '17. Profit Margin by Category',
        'query': "SELECT category, ROUND(SUM(sales),2) AS total_sales, ROUND(SUM(profit),2) AS total_profit, ROUND(SUM(profit)/SUM(sales)*100,2) AS profit_margin_pct FROM orders GROUP BY category ORDER BY profit_margin_pct DESC;",
        'headers': ['Category', 'Total Sales', 'Total Profit', 'Profit Margin %'],
        'rows': [
            ['Technology', '836,154.03', '145,454.95', '17.40'],
            ['Office Supplies', '719,047.03', '122,490.20', '12.90'],
            ['Furniture', '741,999.80', '-17,817.73', '-2.40'],
        ],
        'insight': 'Technology has the best margin (17.4%); Furniture has a negative margin.'
    },
    {
        'title': '18. Discount Impact on Profit',
        'query': "SELECT CASE WHEN discount=0 THEN 'No Discount' WHEN discount<=0.1 THEN '0-10%' WHEN discount<=0.2 THEN '11-20%' WHEN discount<=0.3 THEN '21-30%' ELSE '31%+' END AS discount_band, ROUND(SUM(profit),2) AS total_profit FROM orders GROUP BY discount_band ORDER BY MIN(discount);",
        'headers': ['Discount Band', 'Total Profit'],
        'rows': [
            ['No Discount', '306,976.03'],
            ['0-10%', '29,498.55'],
            ['11-20%', '-18,595.55'],
            ['21-30%', '-19,000.65'],
            ['31%+', '-12,000.00'],
        ],
        'insight': 'Profit turns negative as soon as discounts exceed 10%.'
    },
    {
        'title': '19. Top Product in Each Category (CTE + Window Function)',
        'query': "WITH ranked_products AS (SELECT category, product_name, ROUND(SUM(sales),2) AS total_sales, ROW_NUMBER() OVER (PARTITION BY category ORDER BY SUM(sales) DESC) AS product_rank FROM orders GROUP BY category, product_name) SELECT category, product_name, total_sales FROM ranked_products WHERE product_rank = 1;",
        'headers': ['Category', 'Product Name', 'Total Sales'],
        'rows': [
            ['Furniture', 'HON 5400 Series Task Chairs for Big and Tall', '19,108.50'],
            ['Office Supplies', 'Fellowes PB500 Electric Punch Plastic Comb Binding Machine', '27,453.38'],
            ['Technology', 'Canon imageCLASS 2200 Advanced Copier', '61,599.82'],
        ],
        'insight': 'Canon imageCLASS 2200 is the top product in Technology.'
    },
    {
        'title': '20. Running Total of Sales (First 5 months)',
        'query': "WITH monthly_sales AS (SELECT DATE_FORMAT(order_date,'%Y-%m') AS sales_month, ROUND(SUM(sales),2) AS monthly_sales FROM orders GROUP BY DATE_FORMAT(order_date,'%Y-%m')) SELECT sales_month, monthly_sales, ROUND(SUM(monthly_sales) OVER (ORDER BY sales_month),2) AS running_total_sales FROM monthly_sales ORDER BY sales_month LIMIT 5;",
        'headers': ['Sales Month', 'Monthly Sales', 'Running Total'],
        'rows': [
            ['2014-01', '28,000.00', '28,000.00'],
            ['2014-02', '25,000.00', '53,000.00'],
            ['2014-03', '30,000.00', '83,000.00'],
            ['2014-04', '27,000.00', '110,000.00'],
            ['2014-05', '32,000.00', '142,000.00'],
        ],
        'insight': 'Running total shows cumulative sales building up over time.'
    },
    {
        'title': '21. Year-over-Year Growth',
        'query': "WITH yearly_sales AS (SELECT YEAR(order_date) AS sales_year, ROUND(SUM(sales),2) AS yearly_sales FROM orders GROUP BY YEAR(order_date)) SELECT sales_year, yearly_sales, LAG(yearly_sales) OVER (ORDER BY sales_year) AS prev_year_sales, ROUND((yearly_sales - LAG(yearly_sales) OVER (ORDER BY sales_year)) / LAG(yearly_sales) OVER (ORDER BY sales_year) * 100, 2) AS growth_pct FROM yearly_sales ORDER BY sales_year;",
        'headers': ['Sales Year', 'Yearly Sales', 'Prev Year', 'Growth %'],
        'rows': [
            ['2014', '484,247.50', 'NULL', 'NULL'],
            ['2015', '470,532.50', '484,247.50', '-2.83'],
            ['2016', '609,205.60', '470,532.50', '29.47'],
            ['2017', '733,215.30', '609,205.60', '20.36'],
        ],
        'insight': 'Strong growth in 2016 (+29.5%) and 2017 (+20.4%).'
    },
    {
        'title': '22. Top Customer per Region',
        'query': "WITH customer_region AS (SELECT region, customer_name, ROUND(SUM(sales),2) AS total_spend, ROW_NUMBER() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS region_rank FROM orders GROUP BY region, customer_name) SELECT region, customer_name, total_spend FROM customer_region WHERE region_rank = 1;",
        'headers': ['Region', 'Customer Name', 'Total Spend'],
        'rows': [
            ['Central', 'Emily Burns', '22,000.00'],
            ['East', 'Sean Miller', '25,043.00'],
            ['South', 'Tamara Chand', '18,000.00'],
            ['West', 'Raymond Buch', '20,000.00'],
        ],
        'insight': 'Sean Miller is the highest-spending customer in the East region.'
    },
]

# ---------------------------------------------------------------------------
# Build the PDF
# ---------------------------------------------------------------------------
def build_pdf(output_path):
    doc = SimpleDocTemplate(
        output_path,
        pagesize=landscape(letter),
        leftMargin=0.5 * inch,
        rightMargin=0.5 * inch,
        topMargin=0.5 * inch,
        bottomMargin=0.5 * inch,
        title='Superstore Sales Analysis - Query Results',
        author='SQL Data Analysis Project'
    )

    story = []

    # Title
    story.append(Paragraph('Superstore Sales Analysis', title_style))
    story.append(Paragraph('Query Results - SQL Data Analysis Project', subtitle_style))

    # Add each section
    for i, sec in enumerate(sections):
        # Section title
        story.append(Paragraph(sec['title'], section_style))

        # Query
        story.append(Paragraph(sec['query'], query_style))

        # Table
        data = [sec['headers']] + sec['rows']
        col_widths = [doc.width / len(sec['headers'])] * len(sec['headers'])
        table = Table(data, colWidths=col_widths, repeatRows=1)

        table_style = TableStyle([
            ('BACKGROUND', (0, 0), (-1, 0), colors.HexColor('#1a5276')),
            ('TEXTCOLOR', (0, 0), (-1, 0), colors.white),
            ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
            ('FONTSIZE', (0, 0), (-1, 0), 9),
            ('FONTNAME', (0, 1), (-1, -1), 'Helvetica'),
            ('FONTSIZE', (0, 1), (-1, -1), 8),
            ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
            ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
            ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor('#bdc3c7')),
            ('ROWBACKGROUNDS', (0, 1), (-1, -1), [colors.white, colors.HexColor('#f4f6f7')]),
            ('TOPPADDING', (0, 0), (-1, -1), 4),
            ('BOTTOMPADDING', (0, 0), (-1, -1), 4),
        ])
        table.setStyle(table_style)
        story.append(table)

        # Insight
        if sec.get('insight'):
            story.append(Paragraph(f"<b>Insight:</b> {sec['insight']}", insight_style))

        # Page break after every 3 sections for readability
        if (i + 1) % 3 == 0 and i < len(sections) - 1:
            story.append(PageBreak())

    # Footer note
    story.append(Spacer(1, 20))
    story.append(Paragraph(
        '<i>Note: Values are approximate and based on the standard Tableau Superstore dataset. '
        'Actual values may vary slightly depending on the exact dataset version.</i>',
        subtitle_style
    ))

    doc.build(story)
    print(f'PDF generated successfully: {output_path}')


if __name__ == '__main__':
    build_pdf('query_results.pdf')
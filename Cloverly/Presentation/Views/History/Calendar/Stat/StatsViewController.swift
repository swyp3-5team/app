//
//  StatsViewController.swift
//  Cloverly
//
//  Created by wayblemac02 on 1/2/26.
//

import UIKit
import DGCharts
import SnapKit
import RxSwift
import RxCocoa
import FirebaseAnalytics

class StatsViewController: UIViewController {
    private let viewModel: CalendarViewModel
    private let disposeBag = DisposeBag()
    
    private let emptyStateLabel: AppLabel = {
        let label = AppLabel()
        label.text = "내역이 없습니다."
        label.textColor = .gray
        label.typography = .b2
        label.textAlignment = .center
        label.isHidden = true // 처음엔 숨겨둠
        return label
    }()
    
    private let dateLabel: AppLabel = {
        let label = AppLabel()
        label.textColor = .gray3
        label.typography = .b7
        return label
    }()
    
    private let totalAmount: AppLabel = {
        let label = AppLabel()
        label.textColor = .gray1
        label.typography = .h1
        return label
    }()
    
    private let dividerView: UIView = {
        let view = UIView()
        view.backgroundColor = .gray9
        return view
    }()
    
    private lazy var pieChartView: PieChartView = {
        let chart = PieChartView()
        chart.usePercentValuesEnabled = true
        chart.drawEntryLabelsEnabled = true
        chart.holeColor = .white
        chart.transparentCircleColor = .clear
        chart.holeRadiusPercent = 0.4
        chart.transparentCircleRadiusPercent = 0.45
        
        chart.chartDescription.enabled = false
        chart.drawEntryLabelsEnabled = false
        chart.rotationEnabled = false
        chart.legend.enabled = false
        
        chart.animate(yAxisDuration: 1.0, easingOption: .easeInOutQuad)
        
        return chart
    }()
    
    private lazy var categoryTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .systemBackground
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.rowHeight = 60 // 셀 높이를 넉넉하게
        tableView.register(CategoryTableViewCell.self, forCellReuseIdentifier: CategoryTableViewCell.identifier)
        return tableView
    }()
    
    lazy var segmented = CustomSegmentedControl(selectedIndex: viewModel.selectedIndex, items: ["수입", "지출"], cornerRadius: 17)
    
    init(viewModel: CalendarViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        bind()
        navigationItem.titleView = segmented

        fetchStatistics(index: viewModel.selectedIndex.value)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        AnalyticsManager.shared.logScreenView(screenName: "statistics", screenVisitId: UUID().uuidString)
    }
    
    func configureUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(dateLabel)
        view.addSubview(totalAmount)
        view.addSubview(dividerView)
        view.addSubview(categoryTableView)
        view.addSubview(emptyStateLabel)
        
        dateLabel.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            $0.leading.equalToSuperview().offset(20)
        }
        
        totalAmount.snp.makeConstraints {
            $0.top.equalTo(dateLabel.snp.bottom).offset(8)
            $0.leading.equalToSuperview().offset(20)
        }
        
        dividerView.snp.makeConstraints {
            $0.top.equalTo(totalAmount.snp.bottom).offset(20)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(6)
        }
        
        categoryTableView.snp.makeConstraints {
            $0.top.equalTo(dividerView.snp.bottom)
            $0.leading.trailing.bottom.equalTo(view.safeAreaLayoutGuide)
        }
        
        segmented.snp.makeConstraints {
            $0.width.equalTo(120)
            $0.height.equalTo(34)
        }
        
        emptyStateLabel.snp.makeConstraints {
            $0.top.equalTo(dividerView.snp.bottom).offset(40)
            $0.centerX.equalToSuperview()
        }
        
        // 차트 테이블뷰 헤더에
        let marker = CircleMarkerView()
        marker.chartView = pieChartView // 필수 연결
        pieChartView.marker = marker
        
        let headerContainer = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 280))
        headerContainer.addSubview(pieChartView)
        
        pieChartView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(40)
            $0.centerX.equalToSuperview()
            $0.width.height.equalTo(200)
        }
        
        categoryTableView.tableHeaderView = headerContainer
    }
    
    func bind() {
        viewModel.categoryStatistics
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] stats in
                self?.updateHeader(stats: stats)
                self?.setChartData(data: stats)
                self?.categoryTableView.reloadData()
            })
            .disposed(by: disposeBag)

        // 카테고리 로드 완료 시 아이콘·색 반영
        CategoryStore.shared.categories
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] _ in
                guard let self else { return }
                self.setChartData(data: self.viewModel.categoryStatistics.value)
                self.categoryTableView.reloadData()
            })
            .disposed(by: disposeBag)

        viewModel.selectedIndex
            .distinctUntilChanged()
            .skip(1) // 초기값은 viewDidLoad에서 직접 호출
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] index in
                self?.fetchStatistics(index: index)
            })
            .disposed(by: disposeBag)
    }
    
    private func updateHeader(stats: [CategoryStatistic]) {
        let total = stats.reduce(0) { $0 + $1.totalAmount }
        totalAmount.text = "\(Int(total).withComma)원"

        let isIncome = viewModel.selectedIndex.value == 0
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = isIncome ? "M월 수입" : "M월 지출"
        dateLabel.text = dateFormatter.string(from: viewModel.currentDate.value)
    }

    private func fetchStatistics(index: Int) {
        if index == 0 {
            viewModel.getCategoryStatisticsForIncome(yearMonth: viewModel.currentDate.value)
        } else {
            viewModel.getCategoryStatistics(yearMonth: viewModel.currentDate.value)
        }
    }

    private func categoryColor(for categoryId: Int) -> UIColor {
        CategoryStore.shared.color(id: categoryId)
    }
    
    func setChartData(data: [CategoryStatistic]) {
        if data.isEmpty {
            pieChartView.isHidden = true
            emptyStateLabel.isHidden = false
            
            pieChartView.data = nil
            return
        } else {
            pieChartView.isHidden = false
            emptyStateLabel.isHidden = true
        }
        
        let entries = data.map { PieChartDataEntry(value: $0.totalAmount, label: $0.categoryName) }
        let dataSet = PieChartDataSet(entries: entries, label: "")
        
        let colors = data.map { categoryColor(for: $0.categoryId) }
        
        dataSet.colors = colors
        dataSet.sliceSpace = 0 // 이미지처럼 딱 붙이려면 0, 살짝 떼려면 2
        dataSet.selectionShift = 10
        dataSet.drawValuesEnabled = false
        
        let chartData = PieChartData(dataSet: dataSet)
        pieChartView.data = chartData
        
//        if !data.isEmpty {
//            pieChartView.highlightValue(x: 0, dataSetIndex: 0)
//        }
    }
}

extension StatsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.categoryStatistics.value.count
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = viewModel.categoryStatistics.value[indexPath.row]
        let vc = CategoryExpenseViewController(viewModel: viewModel, categoryId: item.categoryId, categoryName: item.categoryName)
        navigationController?.pushViewController(vc, animated: true)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CategoryTableViewCell.identifier, for: indexPath) as? CategoryTableViewCell else {
            return UITableViewCell()
        }
        
        let stats = viewModel.categoryStatistics.value
        let item = stats[indexPath.row]
        
        // 퍼센트 계산
        let totalSum = stats.reduce(0.0) { $0 + $1.totalAmount }
        let percentage = totalSum == 0 ? 0 : (item.totalAmount / totalSum) * 100
        
        let color = categoryColor(for: item.categoryId)
        
        cell.configure(color: color, name: item.categoryName, amount: item.totalAmount, percent: percentage, categoryId: item.categoryId)
        
        return cell
    }
}
